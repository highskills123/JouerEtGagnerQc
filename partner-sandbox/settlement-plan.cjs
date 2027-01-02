'use strict';
// Synthetic, offline three-way reconciliation ONLY. The signed statement and
// receipt below are our own fixtures, not ayeT or PayPal formats. Neither
// report nor receipt authentication is implemented for an actual provider.
const crypto=require('node:crypto');
const ayet=require('./ayet.cjs');
const fail=(ok,msg)=>{if(!ok)throw Error(msg)};
const token=x=>typeof x==='string'&&/^[A-Za-z0-9_-]{3,128}$/.test(x);
const cents=x=>Number.isSafeInteger(x)&&x>=3&&x<=100000;
function keys(obj,wanted){
 fail(obj&&typeof obj==='object'&&!Array.isArray(obj)&&Object.keys(obj).sort().join(',')===wanted.slice().sort().join(','),'Invalid fixture fields');
}
function validStatement(s){
 keys(s,['fixture','provider','currency','statementId','rows']);
 fail(s.fixture===true&&s.provider==='ayet'&&s.currency==='USD'&&token(s.statementId)&&Array.isArray(s.rows)&&s.rows.length>0&&s.rows.length<=1000,'Invalid statement fixture');
 const seen=new Set();
 for(const r of s.rows){
  keys(r,['event','user','netCents']);
  fail(token(r.event)&&token(r.user)&&cents(r.netCents)&&!seen.has(r.event),'Invalid or duplicate statement event');
  seen.add(r.event);
 }
 return JSON.stringify(['statement-v1',s.statementId,s.provider,s.currency,s.rows.map(r=>[r.event,r.user,r.netCents])]);
}
function validReceipt(r){
 keys(r,['fixture','currency','statementId','receiptId','clearedCents','cleared']);
 fail(r.fixture===true&&r.currency==='USD'&&token(r.statementId)&&token(r.receiptId)&&Number.isSafeInteger(r.clearedCents)&&r.clearedCents>0&&r.clearedCents<=100000000&&typeof r.cleared==='boolean','Invalid receipt fixture');
 return JSON.stringify(['receipt-v1',r.statementId,r.receiptId,r.currency,r.clearedCents,r.cleared]);
}
function mac(data,key){
 fail(typeof key==='string'&&key.length>=16,'Missing fixture key');
 return crypto.createHmac('sha256',key).update(data).digest('hex');
}
const signStatement=(s,k)=>mac(validStatement(s),k);
const signReceipt=(r,k)=>mac(validReceipt(r),k);
function checkSig(actual,expected){
 fail(typeof actual==='string'&&/^[a-fA-F0-9]{64}$/.test(actual)&&crypto.timingSafeEqual(Buffer.from(actual,'hex'),Buffer.from(expected,'hex')),'Invalid independent fixture signature');
}
function plan(input,config){
 fail(input?.fixture===true&&config?.fixture===true,'Sandbox only');
 const {statement,receipt,callbacks}=input;
 fail(new Set([config.callbackKey,config.statementKey,config.receiptKey]).size===3,'Three distinct fixture keys required');
 checkSig(input.statementSignature,signStatement(statement,config.statementKey));
 checkSig(input.receiptSignature,signReceipt(receipt,config.receiptKey));
 fail(receipt.cleared&&receipt.statementId===statement.statementId,'Receipt not cleared or wrong statement');
 fail(Array.isArray(callbacks)&&callbacks.length<=2000,'Invalid callback fixture list');
 const events=new Map();
 for(const c of callbacks){
  keys(c,['query','signature']);
  const e=ayet.verify(c.query,c.signature,{key:config.callbackKey,adslot:config.adslot,users:config.users});
  const prior=events.get(e.transaction);
  if(prior)fail(prior.uid===e.uid&&prior.grossMicros===e.grossMicros&&prior.adslot===e.adslot,'Conflicting callback event');
  // A reversal is terminal even if the original callback arrives afterward.
  if(!prior||!prior.reverse)events.set(e.transaction,e);
 }
 const total=statement.rows.reduce((v,r)=>v+r.netCents,0);
 fail(total===receipt.clearedCents,'Statement total does not match cleared receipt');
 const candidates=[];
 const issues=[];
 for(const row of statement.rows){
  const e=events.get(row.event);
  let reason='';
  if(!e)reason='missing_callback';
  else if(e.reverse)reason='reversed';
  else if(e.uid!==row.user)reason='wrong_user';
  else if(e.grossMicros!==row.netCents*10000)reason='amount_mismatch_or_fractional_cent';
  if(reason)issues.push({event:row.event,reason});
  else candidates.push({event:row.event,user:row.user,netCents:row.netCents,shareCents:Math.floor(row.netCents*40/100)});
 }
 const covered=new Set(statement.rows.map(r=>r.event));
 const pending=[...events.values()].filter(e=>!covered.has(e.transaction)&&!e.reverse).map(e=>e.transaction);
 // No partial release when any statement item is in exception. No data writes,
 // no transfer, no actual receipt verification and never a production flag.
 return Object.freeze({fixture:true,statementId:statement.statementId,status:issues.length?'REVIEW':'MATCHED_FIXTURE',totalCents:total,
  candidateCount:issues.length?0:candidates.length,candidates:issues.length?[]:candidates,issues,unsettledEvents:pending,
  potentialShareCents:issues.length?0:candidates.reduce((v,r)=>v+r.shareCents,0),withdrawableCents:0,productionCreditAllowed:false});
}
module.exports={signStatement,signReceipt,plan};
