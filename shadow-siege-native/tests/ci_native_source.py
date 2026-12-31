"""Run the exact native smoke suite with separate per-test Godot user data."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import os
import shutil
import subprocess
import sys
import tempfile

project = Path(__file__).resolve().parents[1]
godot = shutil.which("godot") or os.environ.get("GODOT_BIN")
if not godot:
    raise SystemExit("Pinned Godot executable unavailable")
tests = sorted((project / "tests").glob("*smoke.gd"))
# Eight full waves with eight independent WebSocket clients and an actual
# reconnect is materially heavier than the ordinary models. Preserve every
# assertion and bound that specific proof on contended headless runners.
NETWORK_TIMEOUTS = {"legion_network_smoke.gd": 240, "grand_economy_room_network_smoke.gd": 180, "vanguard_network_teams_smoke.gd": 240, "vanguard_network_lobby_smoke.gd": 240, "vanguard_ranked_network_smoke.gd": 360, "vanguard_dawnkeeper_network_smoke.gd": 180}

log_root = Path(tempfile.mkdtemp(prefix="native-source-tests-", dir=os.environ.get("RUNNER_TEMP")))
def run(test):
    folder = log_root / test.stem
    folder.mkdir()
    env = os.environ | {key: str(folder / key) for key in ("XDG_DATA_HOME", "XDG_CONFIG_HOME", "XDG_CACHE_HOME")}
    logfile = folder / "test.log"
    try:
        with logfile.open("w") as out:
            result = subprocess.run([godot, "--headless", "--path", str(project), "--script", "res://tests/" + test.name],
                                    stdout=out, stderr=subprocess.STDOUT, env=env, timeout=NETWORK_TIMEOUTS.get(test.name, 120))
        status = result.returncode
    except subprocess.TimeoutExpired:
        status = 124
    content = logfile.read_text(errors="replace")
    error = any(marker in content for marker in ("SCRIPT ERROR", "Parse Error", "Assertion failed"))
    return test.name, status == 0 and not error, content

worker_count = max(1, min(8, int(os.environ.get("SS_SOURCE_WORKERS", "2"))))
print(f"Native source concurrency: {worker_count} isolated workers", flush=True)
with ThreadPoolExecutor(max_workers=worker_count) as workers:
    rows = list(workers.map(run, tests))
for name, passed, log in rows:
    print(f"=== {name}: {'PASS' if passed else 'FAIL'} ===", flush=True)
    print(log, end="" if log.endswith("\n") else "\n", flush=True)
failed = [name for name, passed, _ in rows if not passed]
print(f"Native source: {len(rows)} tests, {len(failed)} failures", flush=True)
if failed:
    print("Failed tests: " + ", ".join(failed), file=sys.stderr)
    raise SystemExit(1)
