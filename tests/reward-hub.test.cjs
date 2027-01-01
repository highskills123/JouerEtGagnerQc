const {test}=require('node:test'),assert=require('node:assert/strict'),C=require('../assets/web/core.js');
test('partner verification is required, idempotent and canonical',()=>{
 let s=C.initial();assert.throws(()=>C.submitOffer(s,'survey-demo'));assert.throws(()=>C.startOffer(s,'unknown'));s=C.startOffer(s,'survey-demo');assert.equal(C.offerStatus(s,'survey-demo'),'started');assert.throws(()=>C.resolveOffer(s,'survey-demo','credited'));s=C.submitOffer(s,'survey-demo');assert.equal(C.pendingOfferTotal(s),100);assert.equal(s.cash,0);assert.equal(s.gross,0);assert.throws(()=>C.request(s,500,'PayPal','demo@example.com'));s=C.resolveOffer(s,'survey-demo','credited');assert.equal(C.pendingOfferTotal(s),0);assert.equal(s.cash,100);assert.equal(s.gross,250);assert.throws(()=>C.resolveOffer(s,'survey-demo','credited'));assert.throws(()=>C.startOffer(s,'survey-demo'));
});
test('decline and older saved balances are preserved',()=>{
 let s=C.offer(C.initial(),C.offers[1]);delete s.offerProgress;assert.equal(C.offerStatus(s,'app-demo'),'credited');s=C.startOffer(s,'game-demo');s=C.submitOffer(s,'game-demo');s=C.resolveOffer(s,'game-demo','declined');assert.equal(s.cash,200);assert.equal(s.gross,500);assert.equal(C.pendingOfferTotal(s),0);assert.equal(C.offerStatus(s,'game-demo'),'declined');assert.throws(()=>C.resolveOffer(s,'game-demo','credited'));
});
