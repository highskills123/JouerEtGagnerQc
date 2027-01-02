-- Continuation of isolated security_v14.sql fixture, no external systems.
-- Bob already has $8 credit from evt2; Alice held for review.
select jg_us_private.record_settlement('ayet','evt2','00000000-0000-0000-0000-000000000002',2000,'ci-cleared-receipt-2');
select public.test_expect_error('select jg_us_private.record_settlement(''ayet'',''evt2'',''00000000-0000-0000-0000-000000000002'',3000,''ci-cleared-receipt-2'')','Conflicting settlement');
select jg_us_private.record_reversal('ayet','evt-before','00000000-0000-0000-0000-000000000002',2000,'ci-reversal-before');
select public.test_expect_error('select jg_us_private.record_settlement(''ayet'',''evt-before'',''00000000-0000-0000-0000-000000000002'',2000,''ci-late-receipt'')','Reversed event cannot settle');
select jg_us_private.record_settlement('ayet','evt4','00000000-0000-0000-0000-000000000002',1000,'ci-receipt-4');
select public.test_expect_error('select jg_us_private.record_reversal(''ayet'',''evt4'',''00000000-0000-0000-0000-000000000001'',1000,''ci-wrong-user'')','Reversal does not match settlement');
set role authenticated;
select set_config('test.uid','00000000-0000-0000-0000-000000000006',false);
select public.test_expect_error('select jg_us_private.record_settlement(''ayet'',''fake'',''00000000-0000-0000-0000-000000000002'',1000,''fake'')','permission denied');
select public.test_expect_error('select * from jg_us_private.settled_events','permission denied');
select public.test_expect_error('select public.jg_us_admin_credit(''00000000-0000-0000-0000-000000000002'',''ayet'',''not-settled'',2000)','Independent settlement required');
select public.test_expect_error('select public.jg_us_admin_credit(''00000000-0000-0000-0000-000000000002'',''ayet'',''evt4'',1100)','Independent settlement required');
select public.test_expect_error('select public.jg_us_admin_credit(''00000000-0000-0000-0000-000000000002'',''ayet'',''evt1'',2000)','Independent settlement required');
select public.test_expect_error('select public.jg_us_admin_credit(''00000000-0000-0000-0000-000000000002'',''ayet'',''evt-before'',2000)','Partner event reversed');
select public.jg_us_admin_credit('00000000-0000-0000-0000-000000000002','ayet','evt4',1000);
reset role;
select public.test_expect_true((select cash=1200 from jg_us_private.accounts where uid='00000000-0000-0000-0000-000000000002'),'only matching cleared event credits 40% once');
select jg_us_private.record_reversal('ayet','evt2','00000000-0000-0000-0000-000000000002',2000,'ci-reversal-2');
select jg_us_private.record_reversal('ayet','evt2','00000000-0000-0000-0000-000000000002',2000,'ci-reversal-2');
select public.test_expect_true((select count(*)=2 from jg_us_private.reversed_events),'idempotent reversal tombstones');
select public.test_expect_true((select cash=1200 from jg_us_private.accounts where uid='00000000-0000-0000-0000-000000000002'),'no silent clawback or fabricated debt');
set role authenticated;
select set_config('test.uid','00000000-0000-0000-0000-000000000002',false);
select public.test_expect_true((public.jg_us_dashboard()->>'reviewHold')::boolean,'previously credited reversal places hold');
select public.test_expect_error('select public.jg_us_withdraw(500,''PayPal'',''bob@example.invalid'')','Account requires additional review');
reset role;
select 'PE_SQL_RECONCILIATION_OK' as result;
