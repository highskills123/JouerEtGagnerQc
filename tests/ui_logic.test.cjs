const test=require('node:test'), assert=require('node:assert/strict'), vm=require('node:vm'), fs=require('node:fs'), root=require('node:path').join(__dirname,'../assets/web');
function harness(store={}){
 const listeners={};const app={innerHTML:'',addEventListener:(name,fn)=>listeners[name]=fn};
 const ctx=vm.createContext({console,document:{body:{dataset:{}},querySelector:()=>app},localStorage:{getItem:k=>store[k],setItem:(k,v)=>store[k]=v},setTimeout,clearTimeout,Intl,confirm:()=>true,FormData:class{constructor(f){this.f=f}get(k){return this.f.values?.[k]??null}},crypto:require('node:crypto').webcrypto});
 vm.runInContext('window=globalThis;window.scrollTo=()=>{};window.JG_CONFIG={};',ctx);
 for(const file of ['core.js','tower-defense.js','tower-ui.js','app.js'])vm.runInContext(fs.readFileSync(root+'/'+file,'utf8'),ctx);
 const tick=()=>new Promise(r=>setImmediate(r));
 const click=async(d)=>{listeners.click({target:{closest:()=>({dataset:d,disabled:false})}});await tick()};
 const submit=async(id,values,dataset={},decision)=>{listeners.submit({preventDefault(){},target:{id,values,dataset},submitter:{value:decision}});await tick()};
 const val=()=>JSON.parse(store['play-earn-us-demo-v2']);
 return {app,ctx,click,submit,val,store,read:expr=>vm.runInContext(expr,ctx)};
}
test('all six games, goal, cosmetic shop, session data',async()=>{
 let h=harness();assert.match(h.app.innerHTML,/Earn your way/);await h.click({action:'daily'});assert.equal(h.val().coins,170);await h.click({action:'daily'});assert.equal(h.val().coins,170);
 for(const type of ['math','sequence','word','color','trivia']){await h.click({game:type});for(let i=0;i<5;i++){let q=h.read('game.q.correct');await h.click({answer:String(q)})}assert.match(h.app.innerHTML,/Game complete!/);await h.click({action:'finish'});await h.click({action:'finish'});}
 await h.click({game:'memory'});let deck=h.read('game.deck');for(const x of new Set(deck)){let indices=deck.map((v,i)=>v===x?i:-1).filter(i=>i>=0);for(const i of indices)await h.click({match:String(i)})}
 await h.click({action:'finish'});assert.equal(h.val().plays,6);assert.equal(h.val().coins,320);assert.equal(h.val().cash,0);
 await h.click({action:'goal'});assert.equal(h.val().coins,395);await h.click({action:'goal'});assert.equal(h.val().coins,395);
 await h.click({action:'shop'});await h.click({action:'theme:mint'});assert.equal(h.val().coins,195);assert.equal(h.val().equipped,'mint');await h.click({action:'theme:mint'});assert.equal(h.val().coins,195);
 await h.click({action:'achievements'});assert.match(h.app.innerHTML,/First win/);assert.match(h.app.innerHTML,/Earned/);
 const h2=harness(h.store);assert.match(h2.app.innerHTML,/195/);assert.equal(h2.read('demo.equipped'),'mint');
});
test('offer filters, practice forms, wallet, admin and account lock',async()=>{
 let h=harness();await h.click({nav:'missions'});await h.click({filter:'Surveys'});assert.match(h.app.innerHTML,/Quick opinion survey/);assert.doesNotMatch(h.app.innerHTML,/Explore a new app/);
 for(const id of ['survey-demo','app-demo','game-demo','research-demo','trial-demo']){await h.click({action:'offer:'+id});assert.match(h.app.innerHTML,/Practice activity/);await h.click({action:'start-offer:'+id});await h.submit('demo-offer-form',{preference:'Puzzle',duration:'Under 5 minutes',confirm:'on'});}
 assert.equal(h.val().cash,0);assert.equal(h.read('C.pendingOfferTotal(demo)'),820);await h.click({action:'withdraw'});await h.submit('withdraw-form',{amount:'5',method:'PayPal',destination:'demo@example.com'});assert.equal(h.val().cash,0);assert.equal(h.val().held,0);await h.click({action:'admin'});for(const id of ['survey-demo','app-demo','game-demo','research-demo','trial-demo'])await h.click({action:'demo-approve:'+id});assert.equal(h.val().cash,820);await h.click({action:'offer:survey-demo'});await h.submit('demo-offer-form',{preference:'Puzzle',duration:'Under 5 minutes'});assert.equal(h.val().cash,820);
 await h.click({action:'withdraw'});await h.submit('withdraw-form',{amount:'5',method:'PayPal',destination:'demo@example.com'});assert.equal(h.val().cash,320);assert.equal(h.val().held,500);
 await h.click({action:'admin'});await h.submit('',{},{resolve:h.val().requests[0].id},'rejected');assert.equal(h.val().cash,820);
 await h.click({action:'withdraw'});await h.submit('withdraw-form',{amount:'5',method:'Gift card',destination:'demo@example.com'});await h.click({action:'admin'});await h.submit('',{},{resolve:h.val().requests[0].id},'paid');assert.equal(h.val().paid,500);
 await h.click({nav:'wallet'});await h.click({history:'Coins'});assert.doesNotMatch(h.app.innerHTML,/Quick opinion survey/);
 await h.click({nav:'profile'});await h.click({action:'online'});assert.match(h.app.innerHTML,/US Supabase project is not configured/);
});
test('legacy CAD demo storage never imported or relabeled',()=>{const h=harness({'jg-demo-v1':JSON.stringify({cash:9000,schema:1})});assert.equal(h.read('demo.cash'),0);assert.equal(h.read('demo.currency'),'USD')});
test('web preview never invents ad rewards; native callback controls coins',async()=>{
 let h=harness();await h.click({action:'sponsors'});await h.click({action:'adReward'});assert.match(h.app.innerHTML,/Available in the Android app/);assert.equal(h.read('demo.coins'),120);
 h.read("JGAds={postMessage(raw){const x=JSON.parse(raw);if(x.id)jgAdsResponse({id:x.id,earned:false})}}");
 await h.click({action:'adReward'});assert.equal(h.read('demo.coins'),120);
 h.read("JGAds={postMessage(raw){const x=JSON.parse(raw);if(x.id)jgAdsResponse({id:x.id,earned:true,production:false})}}");
 await h.click({action:'adRewardInterstitial'});assert.equal(h.val().coins,140);assert.equal(h.val().cash,0);
});
test('Shadow Siege campaign, placement, defeat lock and a win reward once',async()=>{
 const h=harness();await h.click({nav:'games'});assert.match(h.app.innerHTML,/Shadow Siege/);await h.click({game:'tower'});assert.match(h.app.innerHTML,/Sakura Gate/);await h.click({tdMap:'0'});assert.match(h.app.innerHTML,/td-canvas/);await h.click({tdCell:'0'});assert.equal(h.read('game.td.towers.length'),1);await h.click({tdAction:'upgrade'});assert.equal(h.read('game.td.towers[0].level'),2);await h.click({tdAction:'wave'});assert.equal(h.read('game.td.phase'),'wave');await h.click({tdAction:'pause'});assert.equal(h.read('game.td.paused'),true);await h.click({tdAction:'speed'});assert.equal(h.read('game.td.speed'),2);
 // Simulate an actual no-tower defeat using the engine, not a fabricated result.
 h.read("game.td=TowerDefense.create(0);while(['build','wave'].includes(game.td.phase)){if(game.td.phase==='build')TowerDefense.startWave(game.td);TowerDefense.step(game.td,.1)};render()");
 assert.match(h.app.innerHTML,/SHRINE FALLEN/);await h.click({action:'finish'});assert.equal(h.read('demo.coins'),120);
 await h.click({tdMap:'0'});
 // Run tactical placement/upgrade strategy through the full campaign.
 h.read(`{const T=TowerDefense,s=game.td;const score=(c,r)=>s.path.reduce((v,[x,y])=>v+(Math.hypot(c%10-x,Math.floor(c/10)-y)<=r?1:0),0);const buy=type=>{let cells=Array.from({length:80},(_,i)=>i).filter(i=>!s.pathSet.has(i)&&!T.towerAt(s,i)).sort((a,b)=>score(b,T.TOWERS[type].range)-score(a,T.TOWERS[type].range));return T.place(s,type,cells[0])};buy('spirit');buy('blade');for(let w=1;w<=10;w++){if(w>1){if(s.gold>=105&&!s.towers.some(t=>t.type==='frost'))buy('frost');if(s.gold>=155&&!s.towers.some(t=>t.type==='nova'))buy('nova');for(const t of s.towers)if(t.level<3&&s.gold>=T.upgradeCost(t))T.upgrade(s,t.cell);while(s.gold>=125&&s.towers.length<18){if(buy('spirit'))break;}}T.startWave(s);let n=0;while(s.phase==='wave'&&n++<40000)T.step(s,.05);if(s.phase==='lost')break;}render();}`);
 assert.match(h.app.innerHTML,/REALM DEFENDED/);await h.click({action:'finish'});assert.equal(h.val().coins,145);assert.equal(h.val().cash,0);await h.click({action:'finish'});assert.equal(h.val().coins,145);assert.equal(h.val().plays,1);
 await h.click({nav:'games'});await h.click({game:'tower'});assert.match(h.app.innerHTML,/Best: 15\/15 lives/);
});
test('Ascension loadout, locked stages, saved checkpoint and training are functional',async()=>{
 const h=harness({'play-earn-td-campaign-v1':JSON.stringify({'2':15})});await h.click({nav:'games'});await h.click({game:'tower'});assert.match(h.app.innerHTML,/ASCENSION/);assert.match(h.app.innerHTML,/Frozen Peaks/);assert.equal(h.read('TowerUI.unlocked(TowerUI.progress(),3)'),true);assert.equal(h.read('TowerUI.unlocked(TowerUI.progress(),4)'),false);
 await h.click({tdAction:'talentTab'});assert.match(h.app.innerHTML,/Guardian training/);await h.click({tdTrain:'wealth'});assert.equal(h.read('TowerUI.progress().talents.wealth'),1);await h.click({tdTrain:'power'});assert.equal(h.read('TowerUI.progress().talents.power'),0);
 await h.click({tdAction:'battleTab'});await h.click({tdHero:'yuki'});await h.click({tdDifficulty:'hard'});await h.click({tdMap:'3'});assert.equal(h.read('game.td.hero.type'),'yuki');assert.equal(h.read('game.td.difficulty'),'hard');
 await h.click({tdType:'flame'});await h.click({tdCell:'0'});assert.equal(h.read('game.td.towers[0].type'),'flame');await h.click({tdAction:'moveHero'});await h.click({tdCell:'10'});assert.equal(h.read('game.td.hero.cell'),10);
 await h.click({tdAction:'campaign'});assert.match(h.app.innerHTML,/Resume Frozen Peaks/);await h.click({tdAction:'resume'});assert.equal(h.read('game.td.towers[0].type'),'flame');assert.equal(h.read('game.td.hero.cell'),10);assert.equal(h.read('game.td.difficulty'),'hard');assert.equal(h.read('demo.cash'),0);
});
test('Help center clearly distinguishes pending, real partners and arcade rewards',async()=>{const h=harness();await h.click({nav:'profile'});assert.match(h.app.innerHTML,/Help center/);await h.click({action:'help'});assert.match(h.app.innerHTML,/fictional activities/);assert.match(h.app.innerHTML,/non-cash cosmetic rewards/);await h.click({action:'tracking'});assert.match(h.app.innerHTML,/Need help with an offer/);assert.equal(h.read('demo.cash'),0)});
test('progress status filter reflects actual tracked activities',async()=>{const h=harness();await h.click({nav:'missions'});await h.click({action:'offer:survey-demo'});await h.click({action:'start-offer:survey-demo'});await h.click({nav:'tracking'});assert.match(h.app.innerHTML,/Quick opinion survey/);assert.match(h.app.innerHTML,/Started<\/small><h3>1/);await h.click({progressFilter:'Pending'});assert.doesNotMatch(h.app.innerHTML,/Quick opinion survey/);assert.match(h.app.innerHTML,/No offers in this status/);await h.click({progressFilter:'Started'});assert.match(h.app.innerHTML,/Quick opinion survey/);assert.equal(h.read('demo.cash'),0)});
test('cash-out screen hides request form until actual available balance passes minimum',async()=>{const h=harness();await h.click({action:'withdraw'});assert.match(h.app.innerHTML,/You need \$5\.00 more verified/);assert.doesNotMatch(h.app.innerHTML,/id="withdraw-form"/);h.read("save({...demo,cash:620})");await h.click({action:'withdraw'});assert.match(h.app.innerHTML,/max="6\.20"/);assert.match(h.app.innerHTML,/id="withdraw-form"/);await h.submit('withdraw-form',{amount:'5',method:'PayPal',destination:'demo@example.com'});await h.click({action:'withdraw'});assert.match(h.app.innerHTML,/already awaiting review/);assert.doesNotMatch(h.app.innerHTML,/id="withdraw-form"/);assert.equal(h.read('demo.held'),500)});
test('offer search filters title and category with safe escaped input',async()=>{const h=harness();await h.click({nav:'missions'});await h.submit('offer-search-form',{query:'  OPINION  '});assert.match(h.app.innerHTML,/Quick opinion survey/);assert.doesNotMatch(h.app.innerHTML,/Explore a new app/);await h.click({filter:'Apps'});assert.match(h.app.innerHTML,/No offers match these filters/);await h.click({action:'clear-offer-search'});assert.match(h.app.innerHTML,/Explore a new app/);await h.submit('offer-search-form',{query:'"><script>'});assert.doesNotMatch(h.app.innerHTML,/value=""><script>/);assert.match(h.app.innerHTML,/No offers match these filters/);assert.equal(h.read('demo.cash'),0)});
