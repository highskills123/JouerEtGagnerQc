const test=require('node:test'),assert=require('node:assert/strict');
const {FixtureAccountAliases}=require('../partner-sandbox/account-alias.cjs');
const ayet=require('../partner-sandbox/ayet.cjs'),settlement=require('../partner-sandbox/settlement-plan.cjs');
const a='00000000-0000-0000-0000-000000000001',b='00000000-0000-0000-0000-000000000002';
const config={fixture:true,key:Buffer.alloc(32,7),scope:'sandbox-qa'};
test('account aliases are stable within fixture scope and separated by provider, account and environment',()=>{
 const r=new FixtureAccountAliases(config),x=r.register('ayet',a);
 assert.match(x,/^pa_[a-f0-9]{48}$/);assert.equal(x,r.register('ayet',a));assert.equal(x,new FixtureAccountAliases(config).register('ayet',a));
 assert.equal(new Set([x,r.register('ayet',b),r.register('bitlabs',a),r.register('torox',a),r.register('cpx',a),new FixtureAccountAliases({...config,scope:'sandbox-other'}).register('ayet',a),new FixtureAccountAliases({...config,key:Buffer.alloc(32,8)}).register('ayet',a)]).size,7);
 assert.ok(!x.includes(a));assert.equal(r.resolve('ayet',x),a);assert.throws(()=>r.resolve('cpx',x),/Unknown fixture alias/);
 assert.throws(()=>new FixtureAccountAliases(config).resolve('ayet',x),/Unknown fixture alias/);
});
test('fixture registry rejects unknown identities and use outside sandbox; provider allowlists are isolated copies',()=>{
 assert.throws(()=>new FixtureAccountAliases({...config,fixture:false}),/Offline fixture/);
 assert.throws(()=>new FixtureAccountAliases({...config,scope:'production'}),/Offline fixture/);
 assert.throws(()=>new FixtureAccountAliases({...config,key:Buffer.alloc(16)}),/Offline fixture/);
 const r=new FixtureAccountAliases(config),x=r.register('ayet',a),y=r.register('cpx',b);
 for(const id of [null,'person@example.invalid','00000000-0000-0000-0000-00000000000A','1234'])assert.throws(()=>r.register('ayet',id),/UUID/);
 assert.throws(()=>r.register('unknown',a),/provider/);assert.throws(()=>r.resolve('ayet',y),/Unknown fixture alias/);
 const list=r.usersFor('ayet');assert.deepEqual([...list],[x]);list.add(y);assert.deepEqual([...r.usersFor('ayet')],[x]);
});
test('signed callback only accepts its registered provider alias and remains held, never available',()=>{
 const r=new FixtureAccountAliases(config),x=r.register('ayet',a),y=r.register('cpx',a),key='synthetic callback key only',adslot='1';
 const q=uid=>new URLSearchParams({callback_type:'conversion',transaction_id:'fixture-100',payout_usd:'2.50',external_identifier:uid,adslot_id:adslot,is_chargeback:'0'}).toString();
 const ledger=new ayet.SandboxLedger({key,adslot,users:r.usersFor('ayet')});
 for(const uid of [a,y,r.register('torox',b)])assert.throws(()=>ledger.ingest(q(uid),ayet.signature(q(uid),key)),/Unknown sandbox user/);
 assert.equal(ledger.ingest(q(x),ayet.signature(q(x),key)).state,'held');assert.equal(ledger.snapshot(x).heldRewardCents,100);assert.equal(ledger.snapshot(x).withdrawableCents,0);assert.equal(r.resolve('ayet',x),a);
});
test('synthetic statement cannot reconcile to a different registered account alias',()=>{
 const r=new FixtureAccountAliases(config),x=r.register('ayet',a),y=r.register('ayet',b),callbackKey='synthetic callback key',statementKey='synthetic statement key',receiptKey='synthetic receipt key';
 const query=new URLSearchParams({callback_type:'conversion',transaction_id:'fixture-101',payout_usd:'2.50',external_identifier:x,adslot_id:'1',is_chargeback:'0'}).toString();
 const statement={fixture:true,provider:'ayet',currency:'USD',statementId:'statement-101',rows:[{event:'fixture-101',user:y,netCents:250}]};
 const receipt={fixture:true,currency:'USD',statementId:'statement-101',receiptId:'receipt-101',clearedCents:250,cleared:true};
 const c={fixture:true,callbackKey,statementKey,receiptKey,adslot:'1',users:r.usersFor('ayet')};
 const build=()=>settlement.plan({fixture:true,statement,receipt,statementSignature:settlement.signStatement(statement,statementKey),receiptSignature:settlement.signReceipt(receipt,receiptKey),callbacks:[{query,signature:ayet.signature(query,callbackKey)}]},c);
 const wrong=build();assert.equal(wrong.status,'REVIEW');assert.equal(wrong.candidateCount,0);assert.equal(wrong.issues[0].reason,'wrong_user');assert.equal(wrong.withdrawableCents,0);
 statement.rows[0].user=x;const right=build();assert.equal(right.status,'MATCHED_FIXTURE');assert.equal(right.potentialShareCents,100);assert.equal(right.withdrawableCents,0);assert.equal(right.productionCreditAllowed,false);
});
