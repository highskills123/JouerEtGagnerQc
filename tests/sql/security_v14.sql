-- Isolated Postgres integration tests; JWT context is a trusted test-harness stub, not real Supabase Auth.
create function public.test_expect_error(q text, fragment text) returns void language plpgsql as $$
begin
 begin execute q; exception when others then
  if position(fragment in sqlerrm)>0 then return; end if;
  raise exception 'Unexpected error: %',sqlerrm;
 end;
 raise exception 'Expected error not raised: %',fragment;
end $$;
create function public.test_expect_true(ok boolean,label text) returns void language plpgsql as $$
begin if ok is distinct from true then raise exception 'Assertion failed: %',label; end if; end $$;
insert into auth.users(id,email,email_confirmed_at,is_anonymous,banned_until) values
('00000000-0000-0000-0000-000000000001','alice@example.invalid',now(),false,null),
('00000000-0000-0000-0000-000000000002','bob@example.invalid',now(),false,null),
('00000000-0000-0000-0000-000000000003','unverified@example.invalid',null,false,null),
('00000000-0000-0000-0000-000000000004','anonymous@example.invalid',now(),true,null),
('00000000-0000-0000-0000-000000000005','banned@example.invalid',now(),false,now()+interval '1 day'),
('00000000-0000-0000-0000-000000000006','operator@example.invalid',now(),false,null);
insert into auth.sessions(id,user_id)
select ('10000000-0000-0000-0000-'||right(id::text,12))::uuid,id from auth.users;
set role anon;
select public.test_expect_error('select public.jg_us_dashboard()','permission denied');
reset role;
set role authenticated;
select set_config('test.uid','00000000-0000-0000-0000-000000000003',false);
select set_config('test.session_id','10000000-0000-0000-0000-000000000003',false);
select public.test_expect_error('select public.jg_us_dashboard()','Verified email account required');
select set_config('test.uid','00000000-0000-0000-0000-000000000004',false);
select set_config('test.session_id','10000000-0000-0000-0000-000000000004',false);
select public.test_expect_error('select public.jg_us_dashboard()','Verified email account required');
select set_config('test.uid','00000000-0000-0000-0000-000000000005',false);
select set_config('test.session_id','10000000-0000-0000-0000-000000000005',false);
select public.test_expect_error('select public.jg_us_dashboard()','Verified email account required');
select set_config('test.uid','00000000-0000-0000-0000-000000000001',false);
select set_config('test.session_id','10000000-0000-0000-0000-000000000001',false);
select public.test_expect_true((public.jg_us_dashboard()->>'emailVerified')::boolean,'verified account');
select public.test_expect_true((public.jg_us_dashboard()->>'securityVersion')::integer=25,'version');
select public.test_expect_error('select * from jg_us_private.accounts','permission denied');
select public.test_expect_error('select public.jg_us_admin_credit(''00000000-0000-0000-0000-000000000001'',''ayet'',''evt1'',2000)','Admin access required');
select public.test_expect_error('select public.jg_us_withdraw(500,''PayPal'',''alice@example.invalid'')','Real rewards disabled');
select set_config('test.uid','00000000-0000-0000-0000-000000000002',false);
select set_config('test.session_id','10000000-0000-0000-0000-000000000002',false);
select public.jg_us_dashboard();
select set_config('test.uid','00000000-0000-0000-0000-000000000006',false);
select set_config('test.session_id','10000000-0000-0000-0000-000000000006',false);
select public.jg_us_dashboard();
reset role;
select public.test_expect_true((select count(*)=3 from jg_us_private.accounts),'only verified accounts created');
-- Test-only switch. All real deployments must remain disabled before approval.
update jg_us_private.settings set live_enabled=true where singleton;
insert into jg_us_private.approved_providers(provider,enabled) values('ayet',true);
insert into jg_us_private.admins(uid) values('00000000-0000-0000-0000-000000000006');
insert into jg_us_private.eligible_users(uid,approved,reviewed_by) values
('00000000-0000-0000-0000-000000000001',true,'00000000-0000-0000-0000-000000000006'),
('00000000-0000-0000-0000-000000000002',true,'00000000-0000-0000-0000-000000000006');
select jg_us_private.record_settlement('ayet','evt1','00000000-0000-0000-0000-000000000001',2000,'ci-cleared-receipt-1');
select jg_us_private.record_settlement('ayet','evt2','00000000-0000-0000-0000-000000000002',2000,'ci-cleared-receipt-2');
set role authenticated;
select public.jg_us_admin_credit('00000000-0000-0000-0000-000000000001','ayet','evt1',2000);
select public.test_expect_error('select public.jg_us_admin_credit(''00000000-0000-0000-0000-000000000001'',''ayet'',''evt1'',2000)','duplicate key');
select public.jg_us_admin_credit('00000000-0000-0000-0000-000000000002','ayet','evt2',2000);
select set_config('test.uid','00000000-0000-0000-0000-000000000001',false);
select set_config('test.session_id','10000000-0000-0000-0000-000000000001',false);
select public.test_expect_true((public.jg_us_dashboard()->>'cash')::int=800,'exact credit / no replay');
select public.jg_us_withdraw(500,'PayPal','Shared@example.invalid') as rid \gset
select set_config('test.uid','00000000-0000-0000-0000-000000000002',false);
select set_config('test.session_id','10000000-0000-0000-0000-000000000002',false);
select public.test_expect_error('select public.jg_us_withdraw(500,''PayPal'',''shared@example.invalid'')','Payout requires additional review');
select public.test_expect_true((public.jg_us_dashboard()->>'cash')::int=800,'blocked withdrawal cannot mutate balance');
reset role;
insert into jg_us_private.risk_holds(uid,reason) values('00000000-0000-0000-0000-000000000001','CI-only review');
set role authenticated;
select set_config('test.uid','00000000-0000-0000-0000-000000000001',false);
select set_config('test.session_id','10000000-0000-0000-0000-000000000001',false);
select public.test_expect_true((public.jg_us_dashboard()->>'reviewHold')::boolean,'hold visible to owner');
select public.test_expect_error('select public.jg_us_withdraw(500,''PayPal'',''other@example.invalid'')','Account requires additional review');
select public.test_expect_error('delete from jg_us_private.risk_holds','permission denied');
select set_config('test.uid','00000000-0000-0000-0000-000000000006',false);
select set_config('test.session_id','10000000-0000-0000-0000-000000000006',false);
select public.test_expect_error('select public.jg_us_admin_credit(''00000000-0000-0000-0000-000000000001'',''ayet'',''evt3'',2000)','Account requires additional review');
select public.test_expect_error(format('select public.jg_us_admin_resolve(%L,''paid'',''ci-reference'')',:'rid'),'Account requires additional review');
select public.jg_us_admin_resolve(:'rid','rejected',null);
reset role;
select public.test_expect_true((select cash=800 and held=0 from jg_us_private.accounts where uid='00000000-0000-0000-0000-000000000001'),'rejected request restores reserve');
select public.test_expect_true((select count(*)=2 from jg_us_private.conversions),'only genuine unique fixture credits');
select 'PE_SQL_SECURITY_OK' as result;
