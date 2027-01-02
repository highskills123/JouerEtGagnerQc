"""Real independent connections to the disposable GitHub Actions Postgres service.

Never use a production database. The earlier tests create a synthetic auth schema
and CI-only live flag; this runner requires that fixture and the service ID.
"""
import os
import re
import subprocess
import time

container = os.environ.get("PG_CONTAINER", "")
if not re.fullmatch(r"[a-f0-9]{64}", container):
    raise SystemExit("Expected disposable CI service container ID")
if os.environ.get("GITHUB_ACTIONS") != "true":
    raise SystemExit("CI-only isolated database test")

def command(name, sql):
    return ["docker", "exec", "-e", "PGAPPNAME=" + name, container,
            "psql", "-X", "-U", "postgres", "-d", "postgres", "-v",
            "ON_ERROR_STOP=1", "-Atq", "-c", sql]

def run(sql):
    return subprocess.run(command("pe21_observer", sql), text=True,
                          capture_output=True, check=True, timeout=20).stdout.strip()

def truth(sql, label):
    if run(sql) != "t":
        raise AssertionError(label)

def user(n):
    return f"00000000-0000-0000-0000-{n:012d}"

def session(n):
    return f"10000000-0000-0000-0000-{n:012d}"

def auth(n, sql):
    return f"set role authenticated; select set_config('test.uid','{user(n)}',false); select set_config('test.session_id','{session(n)}',false); {sql};"

def credit(n, event, cents=2000):
    return auth(6, f"select public.jg_us_admin_credit('{user(n)}','ayet','{event}',{cents})")

def withdraw(n, dest):
    return auth(n, f"select public.jg_us_withdraw(500,'PayPal','{dest}')")

def settle(n, event, cents=2000):
    return f"select jg_us_private.record_settlement('ayet','{event}','{user(n)}',{cents},'ci-{event}');"

def reversal(n, event, cents=2000):
    return f"select jg_us_private.record_reversal('ayet','{event}','{user(n)}',{cents},'ci-reversal-{event}');"

def wait_for(sql, label, proc):
    deadline = time.monotonic() + 8
    while time.monotonic() < deadline:
        if proc.poll() is not None:
            raise AssertionError(f"{label}: session exited before blocking: {proc.communicate()}")
        if run(sql) == "t":
            return
        time.sleep(.12)
    raise AssertionError(f"{label}: expected database wait was not observed")

def race(label, first, second, error=None):
    # A performs the real operation and holds its transaction open. B must
    # genuinely block on A, as seen in pg_blocking_pids, before A commits.
    a = subprocess.Popen(command("pe21_a", f"begin; set local statement_timeout='15s'; {first} select pg_sleep(5); commit;"),
                         text=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    b = None
    try:
        wait_for("select exists(select 1 from pg_stat_activity where application_name='pe21_a' and wait_event='PgSleep')", label, a)
        b = subprocess.Popen(command("pe21_b", "set statement_timeout='15s'; " + second),
                             text=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        wait_for("""select exists(select 1 from pg_stat_activity b
                    join pg_stat_activity a on a.pid=any(pg_blocking_pids(b.pid))
                    where b.application_name='pe21_b' and a.application_name='pe21_a')""", label, b)
        ao, ae = a.communicate(timeout=20)
        bo, be = b.communicate(timeout=20)
        if a.returncode != 0:
            raise AssertionError(f"{label}: first transaction failed: {ae}")
        if error:
            if b.returncode == 0 or error not in be:
                raise AssertionError(f"{label}: expected {error!r}, got {bo!r} {be!r}")
        elif b.returncode != 0:
            raise AssertionError(f"{label}: second transaction failed: {be}")
        print(f"PE_SQL_RACE_OK {label}", flush=True)
    finally:
        for p in (a, b):
            if p is not None and p.poll() is None:
                p.kill()
                p.communicate(timeout=5)

truth("select exists(select 1 from auth.users where email='operator@example.invalid') and (select live_enabled from jg_us_private.settings)", "CI fixture not loaded")
for n in range(21, 28):
    run(f"insert into auth.users(id,email,email_confirmed_at,is_anonymous) values('{user(n)}','race{n}@example.invalid',now(),false);"
        f"insert into auth.sessions(id,user_id) values('{session(n)}','{user(n)}');"
        f"insert into jg_us_private.accounts(uid) values('{user(n)}');"
        f"insert into jg_us_private.eligible_users(uid,approved,reviewed_by) values('{user(n)}',true,'{user(6)}');")
for n in (21, 22, 23):
    run(settle(n, f"fund{n}"))
    run(credit(n, f"fund{n}"))

race("same-account-withdrawal", withdraw(21, "race21@example.invalid"), withdraw(21, "alternative21@example.invalid"), "Insufficient available cash")
truth(f"select cash=300 and held=500 from jg_us_private.accounts where uid='{user(21)}'", "same account reserve")
truth(f"select count(*)=1 from jg_us_private.withdrawals where uid='{user(21)}'", "one withdrawal")

race("shared-destination", withdraw(22,"RaceShared@example.invalid"), withdraw(23,"raceshared@example.invalid"), "Payout requires additional review")
truth(f"select cash=300 and held=500 from jg_us_private.accounts where uid='{user(22)}'", "first shared destination reserve")
truth(f"select cash=800 and held=0 from jg_us_private.accounts where uid='{user(23)}'", "second shared destination untouched")

run(settle(24,"duplicate"))
race("duplicate-credit", credit(24,"duplicate"), credit(24,"duplicate"), "duplicate key")
truth(f"select cash=800 and held=0 from jg_us_private.accounts where uid='{user(24)}'", "duplicate credit once")
truth("select count(*)=1 from jg_us_private.conversions where event_id='duplicate'", "one conversion")
truth(f"select count(*)=1 from jg_us_private.ledger where uid='{user(24)}' and amount=800", "one credit journal")

run(settle(25,"reverse-first"))
race("reversal-before-credit", reversal(25,"reverse-first"), credit(25,"reverse-first"), "Partner event reversed")
truth(f"select cash=0 from jg_us_private.accounts where uid='{user(25)}'", "reversed before credit")
truth("select count(*)=0 from jg_us_private.conversions where event_id='reverse-first'", "no conversion after reversal")

run(settle(26,"credit-first"))
race("credit-before-reversal", credit(26,"credit-first"), reversal(26,"credit-first"))
truth(f"select cash=800 from jg_us_private.accounts where uid='{user(26)}'", "no silent clawback")
truth(f"select exists(select 1 from jg_us_private.risk_holds where uid='{user(26)}')", "credited reversal forces review")
# Competing settlements with different accounts must serialize on event key,
# even though they lock different account rows.
race("cross-account-settlement", settle(26,"cross-account"), settle(27,"cross-account"), "Conflicting settlement")
truth(f"select count(*)=1 and bool_and(uid='{user(26)}') from jg_us_private.settled_events where event_id='cross-account'", "event receipt belongs to first account only")
print("PE_SQL_CONCURRENCY_OK", flush=True)
