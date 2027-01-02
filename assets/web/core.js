(function(root){'use strict';
const MIN=500, MAX=10000, DAILY=50, GAME=25, DAILY_CAP=20, GOAL=3, GOAL_BONUS=75;
const utcDay=()=>new Date().toISOString().slice(0,10);
const yesterday=day=>{const d=new Date(day+'T00:00:00Z');d.setUTCDate(d.getUTCDate()-1);return d.toISOString().slice(0,10)};
const id=()=>globalThis.crypto?.randomUUID?.() || Date.now().toString(36)+'-'+Math.random().toString(36).slice(2);
const initial=()=>({coins:120,cash:0,held:0,daily:'',streak:0,bestStreak:0,goalDay:'',playDay:'',todayPlays:0,plays:0,done:[],ledger:[],requests:[],gross:0,paid:0,ref:'PLAY-DEMO',code:'',currency:'USD',schema:2,owned:['classic'],equipped:'classic',dailyGames:[],offerProgress:{},supportTickets:[],savedOffers:[],guideDismissed:false});
const copy=s=>JSON.parse(JSON.stringify(s));
const catalog=[{id:'classic',name:'Classic',price:0,icon:'✦',desc:'The original violet look.'},{id:'mint',name:'Mint Rush',price:200,icon:'✿',desc:'Fresh green arcade theme.'},{id:'sunset',name:'Sunset',price:350,icon:'☀',desc:'Warm orange and pink theme.'},{id:'ocean',name:'Blue Wave',price:500,icon:'◈',desc:'Electric ocean-blue theme.'}];
function event(s,label,kind,amount,day=utcDay()){s.ledger.unshift({id:id(),label,kind,amount,at:new Date().toISOString(),day});return s;}
function daily(s,day=utcDay()){if(s.daily===day)throw Error('Daily bonus already claimed.');s=copy(s);s.streak=s.daily===yesterday(day)?(s.streak||0)+1:1;s.bestStreak=Math.max(s.streak,s.bestStreak||0);s.daily=day;s.coins+=DAILY;return event(s,'Daily check-in','coins',DAILY,day);}
function game(s,name,day=utcDay()){s=copy(s);if(s.playDay!==day){s.playDay=day;s.todayPlays=0;s.dailyGames=[]}if(s.todayPlays>=DAILY_CAP)throw Error('Daily game reward limit reached.');s.coins+=GAME;s.plays++;s.todayPlays++;if(!s.dailyGames.includes(name))s.dailyGames.push(name);return event(s,name,'coins',GAME,day);}
function adReward(s,day=utcDay()){s=copy(s);if(s.adDay!==day){s.adDay=day;s.adViews=0}if((s.adViews||0)>=5)throw Error('Daily video bonus limit reached.');s.adViews=(s.adViews||0)+1;s.coins+=20;return event(s,'Video bonus','coins',20,day);}
function goal(s,day=utcDay()){if(s.goalDay===day)throw Error('Daily goal already claimed.');if(s.playDay!==day||s.todayPlays<GOAL)throw Error('Finish 3 games to unlock the daily goal.');s=copy(s);s.goalDay=day;s.coins+=GOAL_BONUS;return event(s,'Daily arcade goal','coins',GOAL_BONUS,day)}
function shop(s,item){const product=catalog.find(x=>x.id===item);if(!product)throw Error('Theme not found.');s=copy(s);if(!s.owned.includes(item)){if(s.coins<product.price)throw Error('Not enough arcade coins.');s.coins-=product.price;s.owned.push(item);event(s,'Unlocked '+product.name,'coins',-product.price);}s.equipped=item;return s;}
function offer(s,o){if(!o||s.done.includes(o.id))throw Error('This demo offer is already complete.');if(!Number.isInteger(o.gross)||!Number.isInteger(o.reward)||o.reward<=0||o.gross<o.reward)throw Error('Invalid conversion.');s=copy(s);s.done.push(o.id);s.cash+=o.reward;s.gross+=o.gross;return event(s,o.title,'cash',o.reward);}
// Fictional US-only redemption products; no gift codes, inventory or provider connection.
const demoGiftCatalog=Object.freeze([
 Object.freeze({id:'retail-us-5',label:'Retail gift card',region:'US',currency:'USD',amount:500,example:'Amazon / Walmart'}),
 Object.freeze({id:'retail-us-10',label:'Retail gift card',region:'US',currency:'USD',amount:1000,example:'Amazon / Walmart'}),
 Object.freeze({id:'gaming-us-5',label:'Gaming gift card',region:'US',currency:'USD',amount:500,example:'Google Play'}),
 Object.freeze({id:'gaming-us-25',label:'Gaming gift card',region:'US',currency:'USD',amount:2500,example:'Google Play'})
]);
const giftOptions=(region,currency)=>region==='US'&&currency==='USD'?demoGiftCatalog:[];
const giftProduct=(sku,region,currency)=>giftOptions(region,currency).find(x=>x.id===sku);
function request(s,cents,method,destination,sku=null,region='US'){if(s.requests.some(r=>r.status==='pending'))throw Error('A cash-out is already pending.');if(!Number.isInteger(cents)||cents<MIN||cents>MAX||cents>s.cash)throw Error('Enter an eligible amount.');if(!['PayPal','Gift card'].includes(method)||!/^\S+@\S+\.\S+$/.test(destination)||destination.length>200)throw Error('Enter a valid delivery email.');const product=method==='Gift card'?giftProduct(sku,region,s.currency):null;if(method==='Gift card'&&(!product||product.amount!==cents))throw Error('Choose an eligible example gift card for your region.');if(method==='PayPal'&&sku)throw Error('Invalid payout product.');s=copy(s);s.cash-=cents;s.held+=cents;s.requests.unshift({id:id(),amount:cents,method,destination,...(product?{productId:product.id,productLabel:product.label,region:product.region,currency:product.currency}:{}),status:'pending',at:new Date().toISOString()});return event(s,'Cash-out requested','cash',-cents);}
function resolve(s,rid,status,ref='DEMO'){if(!['paid','rejected'].includes(status)||status==='paid'&&!ref.trim())throw Error('Invalid status or reference.');s=copy(s);const r=s.requests.find(r=>r.id===rid);if(!r||r.status!=='pending')throw Error('Request already processed or not found.');r.status=status;r.ref=ref;r.resolvedAt=new Date().toISOString();s.held-=r.amount;if(status==='rejected'){s.cash+=r.amount;event(s,'Cash-out declined • balance restored','cash',r.amount);}else{s.paid+=r.amount;event(s,'Cash-out marked paid (demo)','status',0);}return s;}
const money=c=>new Intl.NumberFormat('en-US',{style:'currency',currency:'USD'}).format((Number(c)||0)/100);
const esc=x=>String(x??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const offers=[
 {id:'survey-demo',title:'Quick opinion survey',description:'Practice a short research survey.',category:'Surveys',time:'3 min',gross:250,reward:100,symbol:'✎'},
 {id:'app-demo',title:'Explore a new app',description:'Practice a verified app-install offer.',category:'Apps',time:'5 min',gross:500,reward:200,symbol:'▣'},
 {id:'game-demo',title:'Reach a game milestone',description:'Practice a sponsored game milestone.',category:'Games',time:'15 min',gross:800,reward:320,symbol:'✦'},
 {id:'research-demo',title:'Product feedback',description:'Practice a brand research task.',category:'Surveys',time:'8 min',gross:300,reward:120,symbol:'◉'},
 {id:'trial-demo',title:'Explore a free service',description:'Practice a no-purchase signup offer.',category:'Apps',time:'5 min',gross:200,reward:80,symbol:'↗'}
];
const getOffer=id=>{const o=offers.find(o=>o.id===id);if(!o)throw Error('Unknown practice offer.');return o};
const savedOffers=s=>[...new Set((Array.isArray(s.savedOffers)?s.savedOffers:[]).filter(id=>offers.some(o=>o.id===id)))];
function toggleSavedOffer(s,id){getOffer(id);const next=copy(s),saved=savedOffers(s);next.savedOffers=saved.includes(id)?saved.filter(x=>x!==id):[...saved,id];return next}
function dismissGuide(s){const next=copy(s);next.guideDismissed=true;return next}
const offerStatus=(s,id)=>s.done.includes(id)?'credited':s.offerProgress?.[id]?.status||'available';
const progressStates=['started','pending','credited','declined'];
function offerTimeline(s,id){getOffer(id);const p=s.offerProgress?.[id],valid=e=>e&&progressStates.includes(e.status)&&typeof e.at==='string'&&Number.isFinite(Date.parse(e.at));if(!p)return [];if(Array.isArray(p.history)){const seen=new Set();return p.history.filter(e=>valid(e)&&!seen.has(e.status)&&seen.add(e.status)).slice(0,3).map(e=>({status:e.status,at:e.at}))}return valid(p)?[{status:p.status,at:p.at}]:[]}
function transition(s,id,from,to){getOffer(id);if(offerStatus(s,id)!==from)throw Error('This offer is not eligible for that action.');s=copy(s);const at=new Date().toISOString(),history=[...offerTimeline(s,id),{status:to,at}];s.offerProgress={...s.offerProgress,[id]:{...s.offerProgress?.[id],status:to,at,history}};return s}
const startOffer=(s,id)=>transition(s,id,'available','started');
const submitOffer=(s,id)=>transition(s,id,'started','pending');
function resolveOffer(s,id,decision){if(!['credited','declined'].includes(decision))throw Error('Invalid review decision.');const next=transition(s,id,'pending',decision);return decision==='credited'?offer(next,getOffer(id)):next}
const pendingOfferTotal=s=>offers.filter(o=>offerStatus(s,o.id)==='pending').reduce((sum,o)=>sum+o.reward,0);
// Practice-only support triage, not a provider status API or ticket submission.
const supportIssues=['Missing offer tracking','Reward pending','Account or withdrawal'];
function supportRoute(s,issue,offerId,now=Date.now()){
 if(!supportIssues.includes(issue))throw Error('Choose a support topic.');
 if(issue==='Account or withdrawal')return {route:'account',title:'Play & Earn account support',detail:'Check your Wallet or Profile first. A provider cannot resolve your account, login or withdrawal. No support service is connected yet.'};
 const st=offerStatus(s,offerId);
 if(st==='available')return {route:'not-started',title:'Start the practice offer first',detail:'There is no started activity to diagnose.'};
 if(st==='pending')return {route:'settlement',title:'Tracked, awaiting review',detail:'Your simulated completion is recorded. A pending reward cannot be spent. An offer ticket does not accelerate settlement.'};
 if(st==='credited')return {route:'wallet',title:'Reward credited in practice',detail:'Check the Wallet activity and available balance.'};
 if(st==='declined')return {route:'provider',title:'Review the offer requirements',detail:'A future approved provider may handle a disputed decline from the original offer. No provider is connected.'};
 const first=offerTimeline(s,offerId).find(e=>e.status==='started'),when=first?Date.parse(first.at):NaN;
 if(!Number.isFinite(when)||!Number.isFinite(now)||now<when)return {route:'wait',title:'Tracking time not verified',detail:'No reliable tracking start time is available. Check the activity rather than opening a ticket.'};
 if(now-when<86400000)return {route:'wait',title:'Allow time for tracking',detail:'In the ayeT example workflow, wait at least 24 hours before reporting a missing offer. This practice timer starts when the sample begins; actual provider rules may differ.'};
 return {route:'provider',title:'Provider Reward Status',detail:'In the planned ayeT workflow, open Reward Status for the original offer after the tracking delay. This is a preview only; no provider ticket or data is sent.'};
}
const supportReasons=['Missing reward','Tracking delay','Offer declined','Other offer issue'];
function openSupport(s,offerId,reason){getOffer(offerId);if(!['started','pending','declined','credited'].includes(offerStatus(s,offerId)))throw Error('Start a practice offer first.');if(!supportReasons.includes(reason))throw Error('Select a valid reason.');if((s.supportTickets||[]).some(t=>t.offerId===offerId&&t.status==='open'))throw Error('A demo ticket is already open for this offer.');s=copy(s);s.supportTickets=[{id:id(),offerId,reason,status:'open',at:new Date().toISOString()},...(s.supportTickets||[])].slice(0,50);return s}
function closeSupport(s,ticketId){s=copy(s);const t=(s.supportTickets||[]).find(t=>t.id===ticketId);if(!t||t.status!=='open')throw Error('Open demo ticket not found.');t.status='closed';return s}
const level=plays=>Math.floor((Number(plays)||0)/5)+1;
const api={MIN,MAX,DAILY,GAME,DAILY_CAP,GOAL,GOAL_BONUS,utcDay,yesterday,initial,daily,game,adReward,goal,shop,catalog,offer,offerStatus,offerTimeline,dismissGuide,startOffer,submitOffer,resolveOffer,pendingOfferTotal,savedOffers,toggleSavedOffer,supportIssues,supportRoute,supportReasons,openSupport,closeSupport,giftOptions,giftProduct,request,resolve,money,esc,offers,level};if(typeof module!=='undefined')module.exports=api;else root.Core=api;
})(globalThis);
