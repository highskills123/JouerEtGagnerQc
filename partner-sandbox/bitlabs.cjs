'use strict';
// Offline fixture only: no listener, account, credential, network or wallet.
const crypto=require('node:crypto');
const {amountMicros}=require('./ayet.cjs');
const assert=(ok,msg)=>{if(!ok)throw Error(msg)};
const token=/^[A-Za-z0-9_-]{3,128}$/;
const fields=['uid','tx','raw','offer_id','task_id','offer_state'];
const states=['PENDING','COMPLETED','RECONCILED'];
function signature(rawUrl,secret){
 assert(typeof secret==='string'&&secret.length>=16,'Missing sandbox secret');
 return crypto.createHmac('sha1',secret).update(rawUrl).digest('hex');
}
function verify(rawUrl,{secret,base,users}){
 assert(typeof rawUrl==='string'&&Buffer.byteLength(rawUrl)<=4096,'Invalid callback size');
 // Preserve the exact URL bytes before the final hash. Never decode/re-encode.
 const suffix=/&hash=([a-fA-F0-9]{40})$/.exec(rawUrl);
 assert(suffix,'Missing final signature');
 const unsigned=rawUrl.slice(0,suffix.index);
 assert(!unsigned.includes('#')&&!/%(?![a-fA-F0-9]{2})/.test(unsigned),'Malformed callback');
 const expected=signature(unsigned,secret);
 assert(crypto.timingSafeEqual(Buffer.from(expected,'hex'),Buffer.from(suffix[1],'hex')),'Signature mismatch');
 const endpoint=new URL(base),u=new URL(unsigned);
 assert(endpoint.protocol==='https:'&&!endpoint.username&&!endpoint.password&&!endpoint.search&&!endpoint.hash&&u.origin===endpoint.origin&&u.pathname===endpoint.pathname&&!u.username&&!u.password&&unsigned.startsWith(base+'?'),'Incorrect callback endpoint');
 const parsed=Object.create(null);
 for(const [k,v] of u.searchParams){
  assert(fields.includes(k)&&!(k in parsed)&&!v.includes('\uFFFD'),'Unexpected or duplicate field');
  parsed[k]=v;
 }
 for(const k of fields)assert(Object.hasOwn(parsed,k),'Missing callback field');
 const {uid,tx,raw,offer_id,task_id,offer_state}=parsed;
 assert(token.test(uid)&&users instanceof Set&&users.has(uid),'Unknown sandbox user');
 assert([tx,offer_id,task_id].every(x=>token.test(x)),'Invalid event ID');
 assert(states.includes(offer_state),'Unsupported state');
 const micros=amountMicros(raw);
 return Object.freeze({provider:'bitlabs',uid,tx,offer_id,task_id,state:offer_state,micros});
}
class SandboxLedger {
 #entries=new Map(); #config;
 constructor(config){this.#config={secret:config.secret,base:config.base,users:new Set(config.users)}}
 ingest(url){
  const e=verify(url,this.#config),prior=this.#entries.get(e.tx);
  if(prior){
   assert(prior.uid===e.uid&&prior.offer_id===e.offer_id&&prior.task_id===e.task_id&&prior.micros===e.micros,'Conflicting transaction');
   if(states.indexOf(e.state)<=states.indexOf(prior.state))return {state:prior.state,duplicate:true};
  }
  // RECONCILED is terminal, including reversal before completion.
  this.#entries.set(e.tx,e);
  return {state:e.state,duplicate:false};
 }
 snapshot(uid){
  let pendingGrossMicros=0,heldGrossMicros=0,heldRewardCents=0,reconciled=0;
  for(const e of this.#entries.values())if(e.uid===uid){
   if(e.state==='PENDING')pendingGrossMicros+=e.micros;
   else if(e.state==='COMPLETED'){heldGrossMicros+=e.micros;heldRewardCents+=Math.floor(e.micros*4/100000)}
   else reconciled++;
  }
  return {pendingGrossMicros,heldGrossMicros,heldRewardCents,reconciled,withdrawableCents:0};
 }
}
module.exports={signature,verify,SandboxLedger};
