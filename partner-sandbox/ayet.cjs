'use strict';
/*
 * Server-side fixture adapter only. No HTTP listener, real credentials, user
 * data, payout endpoint or wallet write. This is intentionally not bundled
 * with the Android client. Validate actual placement callbacks before enabling.
 */
const crypto = require('node:crypto');
const HEADER = 'x-ayetstudios-security-hash';
const FIELDS = new Set(['callback_type','transaction_id','payout_usd','external_identifier','adslot_id','is_chargeback','event_name']);
const assert = (ok, msg) => { if (!ok) throw new Error(msg); };
const token = /^[A-Za-z0-9_-]{3,128}$/;
function canonical(query) {
  assert(typeof query === 'string' && Buffer.byteLength(query) <= 4096, 'Invalid callback size');
  const raw = query.startsWith('?') ? query.slice(1) : query;
  assert(!/%(?![0-9a-fA-F]{2})/.test(raw), 'Malformed query');
  const params = new URLSearchParams(raw), seen = new Set();
  for (const [name, value] of params) {
    assert(FIELDS.has(name) && !seen.has(name) && !value.includes('\uFFFD'), 'Unexpected or duplicate field');
    seen.add(name);
  }
  const ordered = new URLSearchParams([...params.entries()].sort(([a],[b])=>a<b?-1:a>b?1:0));
  return {params, encoded: ordered.toString()};
}
function signature(query, key) {
  assert(typeof key==='string' && key.length>=16, 'Missing sandbox key');
  return crypto.createHmac('sha256',key).update(canonical(query).encoded).digest('hex');
}
function amountMicros(value) {
  assert(/^\d{1,6}(\.\d{1,6})?$/.test(value), 'Invalid decimal USD');
  const [whole,fraction=''] = value.split('.');
  const micros = Number(whole)*1_000_000 + Number(fraction.padEnd(6,'0'));
  assert(micros>0 && micros<=1000_000_000, 'Out-of-range payout');
  return micros;
}
function verify(query, provided, {key, adslot, users}) {
  assert(typeof provided==='string' && /^[a-fA-F0-9]{64}$/.test(provided), 'Missing signature');
  const expected=signature(query,key);
  assert(crypto.timingSafeEqual(Buffer.from(provided,'hex'),Buffer.from(expected,'hex')), 'Signature mismatch');
  const {params}=canonical(query);
  for(const field of ['callback_type','transaction_id','payout_usd','external_identifier','adslot_id','is_chargeback']) assert(params.has(field),'Missing callback field');
  const type=params.get('callback_type'), rawId=params.get('transaction_id'), uid=params.get('external_identifier'),
    flag=params.get('is_chargeback'), payout=params.get('payout_usd');
  assert(token.test(uid)&&users instanceof Set&&users.has(uid),'Unknown sandbox user');
  assert(/^\d{1,12}$/.test(String(adslot))&&params.get('adslot_id')===String(adslot),'Incorrect placement');
  const reverse=type==='chargeback';
  assert(reverse?flag==='1'&&rawId.startsWith('r-')&&payout.startsWith('-'):type==='conversion'&&flag==='0'&&!rawId.startsWith('r-')&&!payout.startsWith('-'),'Unsupported or inconsistent callback');
  const transaction=reverse?rawId.slice(2):rawId;
  assert(token.test(transaction),'Invalid transaction ID');
  const grossMicros=amountMicros(reverse?payout.slice(1):payout);
  // Only this immutable, verified envelope may enter the fixture ledger.
  return Object.freeze({provider:'ayet',transaction,uid,adslot:String(adslot),grossMicros,reverse});
}
// For a single fixture process; a future deployment must use transactional DB
// uniqueness and an append-only journal. No writable cash account exists here.
class SandboxLedger {
  #entries=new Map(); #config;
  constructor(config){this.#config={key:config.key,adslot:String(config.adslot),users:new Set(config.users)};}
  ingest(query, header) {
    const e=verify(query,header,this.#config), id=e.provider+':'+e.transaction;
    const prior=this.#entries.get(id);
    if(prior) {
      assert(prior.uid===e.uid&&prior.grossMicros===e.grossMicros&&prior.adslot===e.adslot,'Conflicting transaction');
      if(prior.reverse||!e.reverse) return {state:prior.reverse?'reversed':'held',duplicate:true};
    }
    // Reverse-before-conversion is a tombstone. Never release a late original.
    this.#entries.set(id,e);
    return {state:e.reverse?'reversed':'held',duplicate:false};
  }
  snapshot(uid) {
    let heldGrossMicros=0, heldRewardCents=0, count=0, reversed=0;
    for(const e of this.#entries.values()) if(e.uid===uid) {
      if(e.reverse){reversed++;continue;}
      heldGrossMicros+=e.grossMicros;
      // 40% user share, rounded down per verified event; never over-credit.
      heldRewardCents+=Math.floor(e.grossMicros*4/100_000);
      count++;
    }
    return {heldGrossMicros,heldRewardCents,count,reversed,withdrawableCents:0};
  }
}
module.exports={HEADER,canonical,signature,amountMicros,verify,SandboxLedger};
