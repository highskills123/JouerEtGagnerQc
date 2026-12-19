-- Existing US V2 database ONLY. Backup first. Existing balances remain unchanged.
begin;
create or replace function jg_us_private.admin_credit(p_user uuid,p_provider text,p_event text,p_gross integer) returns void language plpgsql security definer set search_path='' as $$
declare operator uuid:=jg_us_private.must_admin(); reward integer;
begin
 perform jg_us_private.must_live();
 if p_user is null or p_gross is null or p_gross not between 3 and 100000 or p_provider is null or length(trim(p_provider)) not between 1 and 80 or p_event is null or length(trim(p_event)) not between 1 and 160 then raise exception 'Invalid conversion'; end if;
 if not exists(select 1 from jg_us_private.approved_providers where provider=lower(trim(p_provider)) and enabled) then raise exception 'Partner is not approved'; end if;
 if not exists(select 1 from jg_us_private.eligible_users where uid=p_user and approved) then raise exception 'Account eligibility review required'; end if;
 reward:=(p_gross*40)/100;
 insert into jg_us_private.conversions(provider,event_id,uid,gross,reward,verified_by) values(lower(trim(p_provider)),trim(p_event),p_user,p_gross,reward,operator);
 update jg_us_private.accounts set cash=cash+reward where uid=p_user;
 if not found then raise exception 'Account not found'; end if;
 insert into jg_us_private.ledger(uid,label,kind,amount) values(p_user,'Verified partner reward · '||trim(p_provider),'cash',reward);
end $$;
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
