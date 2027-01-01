'use strict';
// Offline CPX catalog projection. No API call, actual user data or crediting.
const {amountMicros}=require('./ayet.cjs');
const assert=(ok,msg)=>{if(!ok)throw Error(msg)};
const token=/^[A-Za-z0-9_-]{3,128}$/;
const TTL=120000;
class SurveyCatalog {
 #catalog=new Map();#users;
 constructor(users){this.#users=new Set(users)}
 #user(uid){assert(token.test(uid)&&this.#users.has(uid),'Unknown sandbox user')}
 ingest(uid,response,now){
  this.#user(uid);
  assert(Number.isSafeInteger(now)&&now>=0,'Invalid time');
  assert(response&&response.status==='success'&&Array.isArray(response.surveys)&&response.surveys.length<=12,'Invalid survey response');
  const prior=this.#catalog.get(uid);
  assert(!prior||now>=prior.at,'Stale catalog response');
  const ids=new Set(),surveys=response.surveys.map(s=>{
   const id=String(s.id??''),minutes=Number(s.loi);
   assert(/^\d{1,18}$/.test(id)&&!ids.has(id),'Invalid or duplicate survey ID');ids.add(id);
   assert(Number.isSafeInteger(minutes)&&minutes>0&&minutes<=180,'Invalid survey duration');
   assert(typeof s.href_new==='string'&&s.href_new.length<=4096,'Missing new entry URL');
   const link=new URL(s.href_new);
   assert(link.protocol==='https:'&&link.hostname==='click.cpx-research.com'&&!link.username&&!link.password&&!link.port,'Untrusted entry URL');
   const publisherMicros=amountMicros(String(s.payout_publisher_usd));
   // User-local payout is not a USD amount; never convert or display it as one.
   const payout=String(s.payout??'');
   assert(/^\d{1,9}(\.\d{1,6})?$/.test(payout),'Invalid local payout');
   return Object.freeze({id,minutes,publisherMicros,localPayout:payout,qualification:s.type==='need_qualification',sandbox:true,launchable:false});
  });
  this.#catalog.set(uid,{at:now,surveys});
  return this.read(uid,now);
 }
 read(uid,now){
  this.#user(uid);assert(Number.isSafeInteger(now)&&now>=0,'Invalid time');
  const entry=this.#catalog.get(uid);
  if(!entry||now<entry.at||now-entry.at>=TTL)return {expired:true,surveys:[],withdrawableCents:0};
  // Deliberately excludes the owner-specific entry link and raw response.
  return {expired:false,surveys:entry.surveys.map(s=>({...s})),withdrawableCents:0};
 }
}
module.exports={SurveyCatalog,TTL};
