'use strict';
// Offline fixture only: no network, storage service, credentials, real IDs,
// payout or account creation. The reverse lookup must stay on the server.
const {createHmac}=require('node:crypto');
const allowed=new Set(['ayet','bitlabs','cpx','torox']);
const uuid=/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/;
const aliasPattern=/^pa_[a-f0-9]{48}$/;
function provider(p){if(!allowed.has(p))throw Error('Unknown fixture provider');return p}
class FixtureAccountAliases {
 #key; #scope; #aliases=new Map();
 constructor({fixture,key,scope}={}){
  if(fixture!==true||!Buffer.isBuffer(key)||key.length!==32||typeof scope!=='string'||!/^sandbox-[a-z0-9-]{1,32}$/.test(scope))throw Error('Offline fixture configuration required');
  this.#key=Buffer.from(key);
  this.#scope=scope;
 }
 register(p,account){
  provider(p);
  if(typeof account!=='string'||!uuid.test(account))throw Error('Canonical synthetic account UUID required');
  const alias='pa_'+createHmac('sha256',this.#key).update(JSON.stringify(['play-earn-alias-v1',this.#scope,p,account])).digest('hex').slice(0,48);
  const k=p+':'+alias,prior=this.#aliases.get(k);
  if(prior&&prior!==account)throw Error('Fixture alias collision');
  this.#aliases.set(k,account);
  return alias;
 }
 resolve(p,alias){
  provider(p);
  if(typeof alias!=='string'||!aliasPattern.test(alias))throw Error('Unknown fixture alias');
  const account=this.#aliases.get(p+':'+alias);
  if(!account)throw Error('Unknown fixture alias');
  return account;
 }
 usersFor(p){
  provider(p);
  // A copy of registered identifiers for this provider; no internal IDs.
  const prefix=p+':';
  return new Set([...this.#aliases.keys()].filter(k=>k.startsWith(prefix)).map(k=>k.slice(prefix.length)));
 }
}
module.exports={FixtureAccountAliases};
