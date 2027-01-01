'use strict';
// Offline quarantine fixture, NEVER a crediting endpoint. Torox's documented
// legacy MD5 binds oid+user_id only; it does NOT authenticate payout or event ID.
const crypto=require('node:crypto');
const {amountMicros}=require('./ayet.cjs');
const assert=(condition,message)=>{if(!condition)throw Error(message)};
const token=/^[A-Za-z0-9_-]{1,128}$/;
const IPS=new Set(['44.212.211.226']);
const fields=new Set(['id','oid','amount','currency_name','user_id','payout','o_name','sig','package_id','ip_address','event','subid1','subid2','subid3','click_ts','conversion_ts']);
const required=['id','oid','amount','currency_name','user_id','payout','sig'];
function signature(oid,uid,key){
 assert(typeof key==='string'&&key.length>=16,'Missing sandbox key');
 return crypto.createHash('md5').update(oid+'-'+uid+'-'+key).digest('hex');
}
function verify(query,transportIp,{key,users,currency}){
 // This input models a trusted remote socket address, not a client header.
 assert(IPS.has(transportIp),'Untrusted transport peer');
 assert(typeof query==='string'&&Buffer.byteLength(query)<=8192&&!/%(?![a-fA-F0-9]{2})/.test(query),'Malformed callback');
 const parsed=Object.create(null);
 for(const [k,v] of new URLSearchParams(query)){
  assert(fields.has(k)&&!(k in parsed)&&!v.includes('\uFFFD'),'Unexpected or duplicate field');
  parsed[k]=v;
 }
 for(const k of required)assert(Object.hasOwn(parsed,k),'Missing callback field');
 const {id,oid,user_id,amount,payout,currency_name,sig}=parsed;
 assert([id,oid,user_id].every(x=>token.test(x)&&x!=='0'),'Invalid event ID');
 assert(users instanceof Set&&users.has(user_id),'Unknown sandbox user');
 assert(typeof currency==='string'&&currency_name===currency,'Unexpected currency');
 assert(/^[a-fA-F0-9]{32}$/.test(sig),'Invalid signature');
 const expected=signature(oid,user_id,key);
 assert(crypto.timingSafeEqual(Buffer.from(expected,'hex'),Buffer.from(sig,'hex')),'Signature mismatch');
 const negAmount=amount.startsWith('-'),negPayout=payout.startsWith('-');
 assert(negAmount===negPayout,'Inconsistent reversal signs');
 const grossMicros=amountMicros(negPayout?payout.slice(1):payout);
 // Amount is only a reported provider-currency value, never trusted for credit.
 assert(/^\d{1,9}(\.\d{1,6})?$/.test(negAmount?amount.slice(1):amount),'Invalid reported reward');
 return Object.freeze({id,oid,uid:user_id,amount,payoutMicros:negPayout?-grossMicros:grossMicros,currency:currency_name,reversal:negPayout,event:parsed.event||'',trust:'unreconciled-partial-signature'});
}
class Quarantine {
 #records=new Map();#config;
 constructor(config){this.#config={key:config.key,users:new Set(config.users),currency:config.currency}}
 ingest(query,transportIp){
  const e=verify(query,transportIp,this.#config),prior=this.#records.get(e.id);
  if(prior){
   assert(JSON.stringify(prior)===JSON.stringify(e),'Conflicting conversion ID');
   return {state:'quarantined',duplicate:true};
  }
  this.#records.set(e.id,e);
  return {state:'quarantined',duplicate:false};
 }
 snapshot(uid){
  const rows=[...this.#records.values()].filter(x=>x.uid===uid);
  return {unreconciled:rows.length,reversals:rows.filter(x=>x.reversal).length,availableCents:0,heldRewardCents:0,withdrawableCents:0};
 }
}
module.exports={signature,verify,Quarantine};
