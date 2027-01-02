-- US V4: dedicated new Supabase project, run once. USD cents only. Never migrate/relabel existing CAD balances. Keep jg_us_private unexposed.
begin;
create schema jg_us_private;
revoke all on schema jg_us_private from public,anon,authenticated;
grant usage on schema jg_us_private to authenticated;
create table jg_us_private.settings(singleton boolean primary key default true check(singleton), live_enabled boolean not null default false);
insert into jg_us_private.settings default values;
create table jg_us_private.accounts(uid uuid primary key references auth.users(id),coins bigint not null default 120 check(coins>=0),cash bigint not null default 0 check(cash>=0),held bigint not null default 0 check(held>=0),plays bigint not null default 0,daily date,streak integer not null default 0 check(streak>=0),best_streak integer not null default 0 check(best_streak>=0),play_day date,today_plays integer not null default 0 check(today_plays between 0 and 20),goal_day date,owned text[] not null default ARRAY['classic']::text[],equipped text not null default 'classic',referral text not null unique default upper(substr(replace(gen_random_uuid()::text,'-',''),1,16)),referred_by uuid references jg_us_private.accounts(uid));
create table jg_us_private.admins(uid uuid primary key references auth.users(id));
create table jg_us_private.ledger(id uuid primary key default gen_random_uuid(),uid uuid not null references jg_us_private.accounts(uid),label text not null,kind text not null check(kind in ('cash','coins','status')),amount bigint not null,at timestamptz not null default now());
create index ledger_user_at on jg_us_private.ledger(uid,at desc);
create table jg_us_private.conversions(provider text not null,event_id text not null,uid uuid not null references jg_us_private.accounts(uid),gross integer not null check(gross between 2 and 100000),reward integer not null check(reward>0 and reward<=gross),verified_by uuid not null references auth.users(id),at timestamptz default now(),primary key(provider,event_id));
create table jg_us_private.withdrawals(id uuid primary key default gen_random_uuid(),uid uuid not null references jg_us_private.accounts(uid),amount integer not null check(amount between 500 and 10000),method text not null check(method in ('PayPal')),destination text not null,status text not null default 'pending' check(status in ('pending','paid','rejected')),reference text,at timestamptz default now(),resolved_at timestamptz,resolved_by uuid references auth.users(id));
create unique index one_pending_withdrawal_per_user on jg_us_private.withdrawals(uid) where status='pending';
create index withdraw_user_at on jg_us_private.withdrawals(uid,at desc);
create unique index unique_payment on jg_us_private.withdrawals(method,reference) where status='paid';
create table jg_us_private.offers(id uuid primary key default gen_random_uuid(),title text not null,description text not null,reward_cents integer not null check(reward_cents>0),category text not null default 'Apps' check(category in ('Surveys','Apps','Games')),duration_label text not null default 'Varies',enabled boolean not null default false);
create table jg_us_private.eligible_users(uid uuid primary key references jg_us_private.accounts(uid),approved boolean not null default false,reviewed_by uuid not null references auth.users(id),reviewed_at timestamptz not null default now());
alter table jg_us_private.eligible_users enable row level security;
-- V14: operator-only holds; no client can write or release a hold.
create table jg_us_private.risk_holds(uid uuid primary key references jg_us_private.accounts(uid),reason text not null check(length(reason) between 1 and 200),at timestamptz not null default now());
alter table jg_us_private.risk_holds enable row level security;
create index withdrawals_destination_review on jg_us_private.withdrawals(lower(trim(destination))) where status in ('pending','paid');
create table jg_us_private.approved_providers(provider text primary key check(provider=lower(trim(provider))),enabled boolean not null default false);
-- V16: private settlement evidence and reversal tombstones; no client writes.
-- Each receipt may cover several events. A single provider/event may be credited once.
create table jg_us_private.settled_events(
 provider text not null references jg_us_private.approved_providers(provider),
 event_id text not null check(length(event_id) between 1 and 160 and event_id=trim(event_id)),
 uid uuid not null references jg_us_private.accounts(uid),
 net_cents integer not null check(net_cents between 3 and 100000),
 receipt_ref text not null check(length(receipt_ref) between 1 and 160 and receipt_ref=trim(receipt_ref)),
 settled_at timestamptz not null default now(),primary key(provider,event_id));
create table jg_us_private.reversed_events(
 provider text not null references jg_us_private.approved_providers(provider),
 event_id text not null check(length(event_id) between 1 and 160 and event_id=trim(event_id)),
 uid uuid not null references jg_us_private.accounts(uid),
 net_cents integer not null check(net_cents between 3 and 100000),
 reversal_ref text not null check(length(reversal_ref) between 1 and 160 and reversal_ref=trim(reversal_ref)),
 at timestamptz not null default now(),primary key(provider,event_id));
alter table jg_us_private.settled_events enable row level security;
alter table jg_us_private.reversed_events enable row level security;
alter table jg_us_private.approved_providers enable row level security;
alter table jg_us_private.settings enable row level security;
alter table jg_us_private.accounts enable row level security;
alter table jg_us_private.admins enable row level security;
alter table jg_us_private.ledger enable row level security;
alter table jg_us_private.conversions enable row level security;
alter table jg_us_private.withdrawals enable row level security;
alter table jg_us_private.offers enable row level security;
revoke all on all tables in schema jg_us_private from public,anon,authenticated;
-- Use the server-owned Auth row, never editable user_metadata or client claims.
create function jg_us_private.require_verified(p_uid uuid) returns void language plpgsql security definer set search_path='' as $$
begin
 if p_uid is null or not exists(select 1 from auth.users u where u.id=p_uid and u.email is not null and u.email_confirmed_at is not null and not coalesce(u.is_anonymous,false) and (u.banned_until is null or u.banned_until<=now())) then
  raise exception 'Verified email account required';
 end if;
end $$;
create function jg_us_private.require_clear(p_uid uuid) returns void language plpgsql security definer set search_path='' as $$
begin
 perform jg_us_private.require_verified(p_uid);
 if exists(select 1 from jg_us_private.risk_holds where uid=p_uid) then raise exception 'Account requires additional review'; end if;
end $$;
create function jg_us_private.me() returns uuid language plpgsql security definer set search_path='' as $$
declare u uuid:=auth.uid(); sid_text text:=auth.jwt()->>'session_id';
begin
 if u is null or coalesce((auth.jwt()->>'is_anonymous')::boolean,false) then raise exception 'Sign in required'; end if;
 perform jg_us_private.require_verified(u);
 -- The JWT signature is validated by the gateway. Require the signed
 -- session's current server-owned row and ownership before any RPC action.
 if sid_text is null or sid_text !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' then
  raise exception 'Active session required' using errcode='28000';
 end if;
 if not exists(select 1 from auth.sessions s where s.id=sid_text::uuid and s.user_id=u) then
  raise exception 'Active session required' using errcode='28000';
 end if;
 insert into jg_us_private.accounts(uid) values(u) on conflict(uid) do nothing;
 return u;
end $$;
create function jg_us_private.must_admin() returns uuid language plpgsql security definer set search_path='' as $$
declare u uuid:=jg_us_private.me();
begin if not exists(select 1 from jg_us_private.admins where uid=u) then raise exception 'Admin access required'; end if; return u; end $$;
create function jg_us_private.must_live() returns void language plpgsql security definer set search_path='' as $$
begin if not coalesce((select live_enabled from jg_us_private.settings where singleton),false) then raise exception 'Real rewards disabled'; end if; end $$;
create function jg_us_private.dashboard() returns jsonb language plpgsql security definer set search_path='' as $$
declare u uuid:=jg_us_private.me(); a jg_us_private.accounts%rowtype; is_admin boolean; active boolean; result jsonb;
begin
 select * into a from jg_us_private.accounts where uid=u;
 select exists(select 1 from jg_us_private.admins where uid=u) into is_admin;
 select live_enabled into active from jg_us_private.settings where singleton;
 result:=jsonb_build_object('currency','USD','market','US','securityVersion',25,'emailVerified',true,'reviewHold',exists(select 1 from jg_us_private.risk_holds where uid=u),'eligible',exists(select 1 from jg_us_private.eligible_users where uid=u and approved),'coins',a.coins,'cash',a.cash,'held',a.held,'plays',a.plays,'daily',a.daily,'streak',a.streak,'bestStreak',a.best_streak,'playDay',a.play_day,'todayPlays',a.today_plays,'goalDay',a.goal_day,'owned',a.owned,'equipped',a.equipped,'paid',coalesce((select sum(amount) from jg_us_private.withdrawals where uid=u and status='paid'),0),'ref',a.referral,
 'code',(select referral from jg_us_private.accounts where uid=a.referred_by),'admin',is_admin,'active',active,
 'ledger',coalesce((select jsonb_agg(to_jsonb(l) order by l.at desc) from (select id,label,kind,amount,at from jg_us_private.ledger where uid=u order by at desc limit 100) l),'[]'::jsonb),
 'requests',coalesce((select jsonb_agg(to_jsonb(w) order by w.at desc) from (select id,amount,method,status,at from jg_us_private.withdrawals where uid=u order by at desc limit 100) w),'[]'::jsonb),
 'offers',case when active then coalesce((select jsonb_agg(to_jsonb(o)) from (select id,title,description,reward_cents,category,duration_label as "time" from jg_us_private.offers where enabled limit 100) o),'[]'::jsonb) else '[]'::jsonb end);
 if is_admin then result:=result||jsonb_build_object('gross',coalesce((select sum(gross) from jg_us_private.conversions),0),'awarded',coalesce((select sum(reward) from jg_us_private.conversions),0),'reconciled_count',(select count(*) from jg_us_private.settled_events),'reversed_count',(select count(*) from jg_us_private.reversed_events),'total_held',coalesce((select sum(held) from jg_us_private.accounts),0),'total_paid',coalesce((select sum(amount) from jg_us_private.withdrawals where status='paid'),0),
 'admin_requests',coalesce((select jsonb_agg(to_jsonb(w)) from (select id,uid,amount,method,destination,status,at from jg_us_private.withdrawals order by (status='pending') desc,at desc limit 100) w),'[]'::jsonb)); end if;
 return result;
end $$;
create function jg_us_private.daily() returns void language plpgsql security definer set search_path='' as $$
declare u uuid:=jg_us_private.me(); today date:=(now() at time zone 'UTC')::date;
begin
 update jg_us_private.accounts set coins=coins+50,streak=case when daily=today-1 then streak+1 else 1 end,best_streak=greatest(best_streak,case when daily=today-1 then streak+1 else 1 end),daily=today where uid=u and daily is distinct from today;
 if not found then raise exception 'Daily bonus already claimed'; end if;
 insert into jg_us_private.ledger(uid,label,kind,amount) values(u,'Daily check-in','coins',50);
end $$;
create function jg_us_private.game(p_game text) returns void language plpgsql security definer set search_path='' as $$
declare u uuid:=jg_us_private.me(); label_text text; today date:=(now() at time zone 'UTC')::date;
begin
 label_text:=case p_game when 'memory' then 'Memory Match' when 'math' then 'Number Rush' when 'sequence' then 'Next Up' when 'word' then 'Word Shuffle' when 'color' then 'Color Clash' when 'trivia' then 'USA Quiz' when 'tower' then 'Shadow Siege' else null end;
 if label_text is null then raise exception 'Unknown game'; end if;
 perform 1 from jg_us_private.accounts where uid=u for update;
 if exists(select 1 from jg_us_private.accounts where uid=u and play_day=today and today_plays>=20) then raise exception 'Daily reward limit reached'; end if;
 if exists(select 1 from jg_us_private.ledger where uid=u and kind='coins' and amount=25 and at>now()-interval '2 seconds') then raise exception 'Try again in a few seconds'; end if;
 update jg_us_private.accounts set coins=coins+25,plays=plays+1,today_plays=case when play_day=today then today_plays+1 else 1 end,play_day=today where uid=u;
 insert into jg_us_private.ledger(uid,label,kind,amount) values(u,label_text,'coins',25);
end $$;
create function jg_us_private.referral(p_code text) returns void language plpgsql security definer set search_path='' as $$
declare u uuid:=jg_us_private.me(); target uuid;
begin
 select uid into target from jg_us_private.accounts where referral=upper(trim(p_code));
 if target is null or target=u then raise exception 'Invalid code'; end if;
 update jg_us_private.accounts set referred_by=target where uid=u and referred_by is null;
 if not found then raise exception 'Referral already set'; end if;
end $$;
create function jg_us_private.withdraw(p_amount integer,p_method text,p_destination text) returns uuid language plpgsql security definer set search_path='' as $$
declare u uuid:=jg_us_private.me(); rid uuid;
begin
 perform jg_us_private.must_live();
 perform 1 from jg_us_private.accounts where uid=u for update;
 perform jg_us_private.require_clear(u);
 if not exists(select 1 from jg_us_private.eligible_users where uid=u and approved) then raise exception 'Account eligibility review required'; end if;
 if p_amount is null or p_amount not between 500 and 10000 or p_method is null or p_method not in ('PayPal') or p_destination is null or length(p_destination)>200 or p_destination !~ '^[^[:space:]@]+@[^[:space:]@]+[.][^[:space:]@]+$' then raise exception 'Invalid cash-out request'; end if;
 -- PayPal email reuse across unrelated accounts needs review, not an automatic ban.
 -- Serialize normalized destination checks so concurrent requests cannot bypass the rule.
 perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(lower(trim(p_destination)),14));
 if exists(select 1 from jg_us_private.withdrawals where lower(trim(destination))=lower(trim(p_destination)) and uid<>u and status in ('pending','paid')) then raise exception 'Payout requires additional review'; end if;
 update jg_us_private.accounts set cash=cash-p_amount,held=held+p_amount where uid=u and cash>=p_amount;
 if not found then raise exception 'Insufficient available cash'; end if;
 if exists(select 1 from jg_us_private.withdrawals where uid=u and status='pending') then raise exception 'A cash-out is already pending'; end if;
 insert into jg_us_private.withdrawals(uid,amount,method,destination) values(u,p_amount,p_method,trim(p_destination)) returning id into rid;
 insert into jg_us_private.ledger(uid,label,kind,amount) values(u,'Cash-out requested','cash',-p_amount);
 return rid;
end $$;
-- The following two helpers are SECURITY INVOKER and are never granted to
-- anon/authenticated. A trusted reconciler must independently authenticate
-- the report/receipt or reversal and match it to the original offer first.
-- They do not fetch reports, verify provider signatures or accept client input.
create function jg_us_private.event_lock(p_provider text,p_event text) returns void language sql security invoker set search_path='' as $$
 select pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(jsonb_build_array(p_provider,p_event)::text,16));
$$;
create function jg_us_private.record_settlement(p_provider text,p_event text,p_user uuid,p_net integer,p_receipt text) returns void language plpgsql security invoker set search_path='' as $$
declare prior jg_us_private.settled_events%rowtype;
begin
 if p_provider is null or p_provider<>lower(trim(p_provider)) or p_event is null or p_event<>trim(p_event) or length(p_event) not between 1 and 160 or p_user is null or p_net is null or p_net not between 3 and 100000 or p_receipt is null or p_receipt<>trim(p_receipt) or length(p_receipt) not between 1 and 160 then raise exception 'Invalid settlement'; end if;
 perform 1 from jg_us_private.accounts where uid=p_user for update;
 if not found then raise exception 'Account not found'; end if;
 perform jg_us_private.event_lock(p_provider,p_event);
 if not exists(select 1 from jg_us_private.approved_providers where provider=p_provider and enabled) then raise exception 'Partner is not approved'; end if;
 if exists(select 1 from jg_us_private.reversed_events where provider=p_provider and event_id=p_event) then raise exception 'Reversed event cannot settle'; end if;
 select * into prior from jg_us_private.settled_events where provider=p_provider and event_id=p_event;
 if found then
  if prior.uid<>p_user or prior.net_cents<>p_net or prior.receipt_ref<>p_receipt then raise exception 'Conflicting settlement'; end if;
  return;
 end if;
 insert into jg_us_private.settled_events(provider,event_id,uid,net_cents,receipt_ref) values(p_provider,p_event,p_user,p_net,p_receipt);
end $$;
create function jg_us_private.record_reversal(p_provider text,p_event text,p_user uuid,p_net integer,p_ref text) returns void language plpgsql security invoker set search_path='' as $$
declare prior jg_us_private.reversed_events%rowtype; settled jg_us_private.settled_events%rowtype;
begin
 if p_provider is null or p_provider<>lower(trim(p_provider)) or p_event is null or p_event<>trim(p_event) or length(p_event) not between 1 and 160 or p_user is null or p_net is null or p_net not between 3 and 100000 or p_ref is null or p_ref<>trim(p_ref) or length(p_ref) not between 1 and 160 then raise exception 'Invalid reversal'; end if;
 perform 1 from jg_us_private.accounts where uid=p_user for update;
 if not found then raise exception 'Account not found'; end if;
 perform jg_us_private.event_lock(p_provider,p_event);
 select * into prior from jg_us_private.reversed_events where provider=p_provider and event_id=p_event;
 if found then
  if prior.uid<>p_user or prior.net_cents<>p_net or prior.reversal_ref<>p_ref then raise exception 'Conflicting reversal'; end if;
  return;
 end if;
 select * into settled from jg_us_private.settled_events where provider=p_provider and event_id=p_event;
 if found and (settled.uid<>p_user or settled.net_cents<>p_net) then raise exception 'Reversal does not match settlement'; end if;
 if exists(select 1 from jg_us_private.conversions where provider=p_provider and event_id=p_event and (uid<>p_user or gross<>p_net)) then raise exception 'Reversal does not match credit'; end if;
 insert into jg_us_private.reversed_events(provider,event_id,uid,net_cents,reversal_ref) values(p_provider,p_event,p_user,p_net,p_ref);
 -- A previously credited reversal is a review signal, not proof of user fraud.
 -- Do not create debt, delete history, or silently claw back a paid reward.
 if exists(select 1 from jg_us_private.conversions where provider=p_provider and event_id=p_event) then
  insert into jg_us_private.risk_holds(uid,reason) values(p_user,'Partner reversal requires reconciliation') on conflict(uid) do nothing;
 end if;
end $$;
create function jg_us_private.admin_credit(p_user uuid,p_provider text,p_event text,p_gross integer) returns void language plpgsql security definer set search_path='' as $$
declare operator uuid:=jg_us_private.must_admin(); reward integer;
begin
 perform jg_us_private.must_live();
 if p_user is null or p_gross is null or p_gross not between 3 and 100000 or p_provider is null or length(trim(p_provider)) not between 1 and 80 or p_event is null or length(trim(p_event)) not between 1 and 160 then raise exception 'Invalid conversion'; end if;
 if not exists(select 1 from jg_us_private.approved_providers where provider=lower(trim(p_provider)) and enabled) then raise exception 'Partner is not approved'; end if;
 perform 1 from jg_us_private.accounts where uid=p_user for update;
 perform jg_us_private.require_clear(p_user);
 if not exists(select 1 from jg_us_private.eligible_users where uid=p_user and approved) then raise exception 'Account eligibility review required'; end if;
 perform jg_us_private.event_lock(lower(trim(p_provider)),trim(p_event));
 if exists(select 1 from jg_us_private.reversed_events where provider=lower(trim(p_provider)) and event_id=trim(p_event)) then raise exception 'Partner event reversed'; end if;
 if not exists(select 1 from jg_us_private.settled_events where provider=lower(trim(p_provider)) and event_id=trim(p_event) and uid=p_user and net_cents=p_gross) then raise exception 'Independent settlement required'; end if;
 reward:=(p_gross*40)/100;
 insert into jg_us_private.conversions(provider,event_id,uid,gross,reward,verified_by) values(lower(trim(p_provider)),trim(p_event),p_user,p_gross,reward,operator);
 update jg_us_private.accounts set cash=cash+reward where uid=p_user;
 if not found then raise exception 'Account not found'; end if;
 insert into jg_us_private.ledger(uid,label,kind,amount) values(p_user,'Verified partner reward · '||trim(p_provider),'cash',reward);
end $$;
create function jg_us_private.admin_resolve(p_id uuid,p_status text,p_reference text) returns void language plpgsql security definer set search_path='' as $$
declare operator uuid:=jg_us_private.must_admin(); r jg_us_private.withdrawals%rowtype;
begin
 if p_status is null or p_status not in ('paid','rejected') then raise exception 'Invalid status'; end if;
 if p_status='paid' and (p_reference is null or length(trim(p_reference)) not between 1 and 160) then raise exception 'External payment reference required'; end if;
 select * into r from jg_us_private.withdrawals where id=p_id for update;
 if not found or r.status<>'pending' then raise exception 'Request not available'; end if;
 if p_status='paid' then
  perform jg_us_private.must_live();
  perform 1 from jg_us_private.accounts where uid=r.uid for update;
  perform jg_us_private.require_clear(r.uid);
  if not exists(select 1 from jg_us_private.eligible_users where uid=r.uid and approved) then raise exception 'Account eligibility review required'; end if;
 end if;
 update jg_us_private.accounts set held=held-r.amount,cash=cash+(case when p_status='rejected' then r.amount else 0 end) where uid=r.uid and held>=r.amount;
 if not found then raise exception 'Reserved balance is inconsistent'; end if;
 update jg_us_private.withdrawals set status=p_status,reference=case when p_status='paid' then trim(p_reference) else null end,resolved_by=operator,resolved_at=now() where id=p_id;
 insert into jg_us_private.ledger(uid,label,kind,amount) values(r.uid,case when p_status='paid' then 'Cash-out paid' else 'Cash-out declined • balance restored' end,case when p_status='paid' then 'status' else 'cash' end,case when p_status='paid' then 0 else r.amount end);
end $$;
create function jg_us_private.goal() returns void language plpgsql security definer set search_path='' as $$
declare u uuid:=jg_us_private.me(); today date:=(now() at time zone 'UTC')::date;
begin
 update jg_us_private.accounts set coins=coins+75,goal_day=today where uid=u and play_day=today and today_plays>=3 and goal_day is distinct from today;
 if not found then raise exception 'Daily goal is not available or already claimed'; end if;
 insert into jg_us_private.ledger(uid,label,kind,amount) values(u,'Daily arcade goal','coins',75);
end $$;
create function jg_us_private.theme(p_theme text) returns void language plpgsql security definer set search_path='' as $$
declare u uuid:=jg_us_private.me(); a jg_us_private.accounts%rowtype; price integer;
begin
 price:=case p_theme when 'classic' then 0 when 'mint' then 200 when 'sunset' then 350 when 'ocean' then 500 else null end;
 if price is null then raise exception 'Unknown theme'; end if;
 select * into a from jg_us_private.accounts where uid=u for update;
 if p_theme=any(a.owned) then update jg_us_private.accounts set equipped=p_theme where uid=u; return; end if;
 if a.coins<price then raise exception 'Not enough arcade coins'; end if;
 update jg_us_private.accounts set coins=coins-price,owned=array_append(owned,p_theme),equipped=p_theme where uid=u;
 insert into jg_us_private.ledger(uid,label,kind,amount) values(u,'Unlocked theme: '||p_theme,'coins',-price);
end $$;
revoke execute on all functions in schema jg_us_private from public,anon,authenticated;
grant execute on function jg_us_private.dashboard(),jg_us_private.goal(),jg_us_private.theme(text),jg_us_private.daily(),jg_us_private.game(text),jg_us_private.referral(text),jg_us_private.withdraw(integer,text,text),jg_us_private.admin_credit(uuid,text,text,integer),jg_us_private.admin_resolve(uuid,text,text) to authenticated;
create function public.jg_us_dashboard() returns jsonb language sql security invoker set search_path='' as $$ select jg_us_private.dashboard() $$;
create function public.jg_us_goal() returns void language sql security invoker set search_path='' as $$ select jg_us_private.goal() $$;
create function public.jg_us_theme(p_theme text) returns void language sql security invoker set search_path='' as $$ select jg_us_private.theme(p_theme) $$;
create function public.jg_us_daily() returns void language sql security invoker set search_path='' as $$ select jg_us_private.daily() $$;
create function public.jg_us_game(p_game text) returns void language sql security invoker set search_path='' as $$ select jg_us_private.game(p_game) $$;
create function public.jg_us_referral(p_code text) returns void language sql security invoker set search_path='' as $$ select jg_us_private.referral(p_code) $$;
create function public.jg_us_withdraw(p_amount integer,p_method text,p_destination text) returns uuid language sql security invoker set search_path='' as $$ select jg_us_private.withdraw(p_amount,p_method,p_destination) $$;
create function public.jg_us_admin_credit(p_user uuid,p_provider text,p_event text,p_gross integer) returns void language sql security invoker set search_path='' as $$ select jg_us_private.admin_credit(p_user,p_provider,p_event,p_gross) $$;
create function public.jg_us_admin_resolve(p_id uuid,p_status text,p_reference text) returns void language sql security invoker set search_path='' as $$ select jg_us_private.admin_resolve(p_id,p_status,p_reference) $$;
revoke execute on function public.jg_us_dashboard(),public.jg_us_goal(),public.jg_us_theme(text),public.jg_us_daily(),public.jg_us_game(text),public.jg_us_referral(text),public.jg_us_withdraw(integer,text,text),public.jg_us_admin_credit(uuid,text,text,integer),public.jg_us_admin_resolve(uuid,text,text) from public,anon,authenticated;
grant execute on function public.jg_us_dashboard(),public.jg_us_goal(),public.jg_us_theme(text),public.jg_us_daily(),public.jg_us_game(text),public.jg_us_referral(text),public.jg_us_withdraw(integer,text,text),public.jg_us_admin_credit(uuid,text,text,integer),public.jg_us_admin_resolve(uuid,text,text) to authenticated;
-- Cosmetic credits only; client callback is not server-side verification.
create function jg_us_private.ad_bonus() returns void language plpgsql security definer set search_path='' as $$
declare u uuid:=jg_us_private.me(); today date:=(now() at time zone 'UTC')::date;
begin
 perform 1 from jg_us_private.accounts where uid=u for update;
 if (select count(*) from jg_us_private.ledger where uid=u and label='Video bonus' and kind='coins' and (at at time zone 'UTC')::date=today)>=5 then raise exception 'Daily video bonus limit reached'; end if;
 if exists(select 1 from jg_us_private.ledger where uid=u and label='Video bonus' and at>now()-interval '120 seconds') then raise exception 'Video bonus cooling down'; end if;
 update jg_us_private.accounts set coins=coins+20 where uid=u;
 insert into jg_us_private.ledger(uid,label,kind,amount) values(u,'Video bonus','coins',20);
end $$;
create function public.jg_us_ad_bonus() returns void language sql security invoker set search_path='' as $$ select jg_us_private.ad_bonus() $$;
revoke execute on function jg_us_private.ad_bonus(), public.jg_us_ad_bonus() from public,anon,authenticated;
grant execute on function jg_us_private.ad_bonus(), public.jg_us_ad_bonus() to authenticated;
commit;
