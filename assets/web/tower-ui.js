(function(root){'use strict';
const TD=root.TowerDefense,E=root.Core.esc;
let raf=null,last=0,acc=0,active=null,canvas=null,context=null,base=null,imgs={},artReady=false,visualTime=0;
const SPRITE_ROWS=['phantom','titan','scout','swift','armor','shield','healer','wraith','boss','boss-enraged','boss-eclipse','warden','husk','splinter','empress','empress-awakened','reflection','hound','tempest','tempest-charged','scarab','sovereign','sovereign-ritual','binder','courier','regent','regent-veil','cinder','moth','matriarch','matriarch-constellation','leech','anchor','cog','chronarch','chronarch-charging','hourglass','ink','archivist','archivist-seal','nullscribe','lattice','monarch','monarch-ward','rime','rimedragon','rimedragon-charge','glassmender','glassharbinger','glassharbinger-charge','ram','solar','solar-charge','stalker','stalker-veiled','lunar','lunar-charge','lunar-veiled','purifier','briar','briarqueen','briarqueen-charge','thorncharger','leviathan','leviathan-charge','undertow','siren','reefking','reefking-charge','opal','sphinx','sphinx-charge','devourer','prismoracle','prismoracle-charge'];
let enemyAtlas=null,heroAtlas=null,guardianAtlas=null;
const autoPausedBattles=new WeakSet();
let battleVisibilityHandler=null,nativeAway=false;
const battleHidden=()=>nativeAway||!!root.document?.hidden;
root.jgNativeLifecycle=(away,returned=false)=>{
 if(typeof away!=='boolean')return;
 // Some WebViews suspend JavaScript before delivering their background event.
 // A native return still establishes that an absence occurred.
 if(!away&&returned===true&&!nativeAway){nativeAway=true;battleVisibilityHandler?.();}
 if(nativeAway===away)return;
 nativeAway=away;battleVisibilityHandler?.();
};
const terrainCache=new Map(),TERRAIN_CACHE_LIMIT=3,requestedRealmArt=new Set();
const artRoot=()=>root.location?.pathname?.endsWith('PREVIEW_US.html')?'assets/web/art/':'art/';
const GUARDIAN_ROWS=['blade','frost','spirit','nova','thunder','flame','prism','bell','gale','sun','moon','tide','phoenix','weaver','rift','harp','dial','quill','exorcist','glacier','cinderblade','obsidian','gate','twilight','beacon','hunter','warder','netter','tidelantern','pearl','oath','etcher','opalspear'];
const HERO_LIST=Object.keys(TD.HEROES),DIFFS=Object.keys(TD.DIFFICULTIES);
const soundKey='play-earn-td-sound-v1',Audio=root.AudioContext||root.webkitAudioContext;
const volumeKey='play-earn-td-volume-v1',VOLUMES={soft:.25,normal:.65,high:1};
let soundEnabled=false,soundContext=null,soundOutput=null,soundVolume='normal';
try{
 soundEnabled=!!Audio&&localStorage.getItem(soundKey)==='on';
 const saved=localStorage.getItem(volumeKey);
 if(Object.hasOwn(VOLUMES,saved))soundVolume=saved;
}catch{}
const CUES={
 ready:[523,659],wave:[196,294],cast:[392,587,784],clear:[392,523,659],win:[392,523,659,784],lost:[294,220,147],ward:[659,311,659],danger:[220,165]
};
function playCue(name,gesture=false){
 if(!soundEnabled||battleHidden()||!Audio)return;
 try{
  if(gesture&&!soundContext){
   soundContext=new Audio();soundOutput=soundContext.createGain();
   soundOutput.gain.value=VOLUMES[soundVolume];soundOutput.connect(soundContext.destination);
  }
  const ctx=soundContext,output=soundOutput;
  if(!ctx||!output)return;
  const play=()=>{
   if(!soundEnabled||soundContext!==ctx||ctx.state!=='running'||battleHidden())return;
   const start=ctx.currentTime;
   CUES[name].forEach((frequency,index)=>{
    const at=start+index*.068,note=ctx.createOscillator(),envelope=ctx.createGain();
    note.type='sine';note.frequency.value=frequency;
    envelope.gain.setValueAtTime(.0001,at);envelope.gain.exponentialRampToValueAtTime(.07,at+.015);
    envelope.gain.exponentialRampToValueAtTime(.0001,at+.13);
    note.connect(envelope);envelope.connect(output);note.start(at);note.stop(at+.15);
    note.onended=()=>{note.disconnect();envelope.disconnect();};
   });
  };
  if(gesture&&ctx.state==='suspended')ctx.resume().then(play).catch(()=>{});
  else play();
 }catch{}
}
function toggleSound(){
 if(!Audio)return;
 soundEnabled=!soundEnabled;
 try{localStorage.setItem(soundKey,soundEnabled?'on':'off');}catch{}
 if(soundEnabled)playCue('ready',true);
 else{
  const ctx=soundContext;try{soundOutput?.disconnect();ctx?.close().catch(()=>{});}catch{}
  soundContext=null;soundOutput=null;
 }
}
function setSoundVolume(level){
 if(!Audio||!Object.hasOwn(VOLUMES,level)||level===soundVolume)return;
 soundVolume=level;
 try{localStorage.setItem(volumeKey,level);}catch{}
 if(soundOutput){
  const gain=soundOutput.gain,now=soundContext.currentTime;
  gain.cancelScheduledValues(now);gain.setTargetAtTime(VOLUMES[level],now,.018);
 }
 if(soundEnabled)playCue('ready',true);
}
function soundSettings(showSwitch=true){
 if(!Audio)return '';
 return '<div class="td-sound-settings" role="group" aria-label="Battle audio settings">'+(showSwitch?soundButton():'')+
  '<div class="td-volume-options" role="group" aria-label="Effects volume">'+Object.keys(VOLUMES).map(level=>
   '<button class="td-mini" data-td-action="volume" data-td-volume="'+level+'" aria-pressed="'+(soundVolume===level)+'">'+
   level[0].toUpperCase()+level.slice(1)+'</button>').join('')+'</div></div>';
}
function soundButton(){
 return Audio?'<button class="td-mini td-sound-switch" data-td-action="sound" aria-label="Battle sound" aria-pressed="'+soundEnabled+'">Sound '+(soundEnabled?'on':'off')+'</button>':'';
}
const effectsKey='play-earn-td-effects-v1',motionPreference=root.matchMedia?.('(prefers-reduced-motion: reduce)');
let calmEffects=false;
try{calmEffects=localStorage.getItem(effectsKey)==='calm';}catch{}
const motionReduced=()=>calmEffects||!!motionPreference?.matches;
function effectsSettings(){
 const system=!!motionPreference?.matches;
 return '<button class="td-mini td-effects-switch" data-td-action="calmEffects" aria-pressed="'+motionReduced()+'"'+(system?' disabled':'')+'>Visual effects: '+(system?'Calm (device setting)':calmEffects?'Calm':'Full')+'</button>';
}
function battleSettings(g){
 const open=!!g.tdSettingsOpen;
 return '<section class="td-battle-settings"><button class="td-mini" data-td-action="battleSettings" aria-controls="td-battle-settings-panel" aria-expanded="'+open+'">Battle settings</button>'+
  '<div id="td-battle-settings-panel"'+(open?'':' hidden')+'>'+soundSettings(false)+effectsSettings()+'</div></section>';
}
function restoreSettingFocus(selector){
 root.queueMicrotask?.(()=>root.document?.querySelector(selector)?.focus({preventScroll:true}));
}
function loadArt(){if(artReady||typeof Image==='undefined')return;artReady=true;
 const atlas=new Image();
 atlas.onload=()=>{if(atlas.naturalWidth===384&&atlas.naturalHeight===SPRITE_ROWS.length*64)enemyAtlas=atlas;};
 atlas.src=artRoot()+'td-enemy-atlas.svg';
 const heroes=new Image();
 heroes.onload=()=>{if(heroes.naturalWidth===256&&heroes.naturalHeight===HERO_LIST.length*64)heroAtlas=heroes;};
 heroes.src=artRoot()+'td-hero-atlas.svg';
 const guardians=new Image();
 guardians.onload=()=>{if(guardians.naturalWidth===192&&guardians.naturalHeight===GUARDIAN_ROWS.length*64)guardianAtlas=guardians;};
 guardians.src=artRoot()+'td-guardian-atlas.svg';
 // The three bundled atlases are authoritative; geometric drawing is the fallback.
 // Do not request missing legacy per-unit WebP files.
}
function loadRealmArt(map){
 if(typeof Image==='undefined'||!TD.MAPS[map]||requestedRealmArt.has(map))return;
 requestedRealmArt.add(map);
 const image=new Image();image.decoding='async';
 image.onload=()=>{
  if(!image.naturalWidth||!image.naturalHeight)return;
  imgs['realm-'+map]=image;terrainCache.delete(map);
  if(active?.td?.map===map)base=null;
 };
 // Absent optional art leaves the vector terrain intact; don't retry on each command.
 image.src=artRoot()+'td-realm-'+map+'.svg';
}
const campaignKey='play-earn-td-campaign-v2',legacyCampaignKey='play-earn-td-campaign-v1';
function progress(){try{
 const v=JSON.parse(localStorage.getItem(campaignKey)||'null');if(v?.records&&v?.talents&&typeof v.records==='object'&&typeof v.talents==='object'&&!Array.isArray(v.records)&&!Array.isArray(v.talents)){v.loot=Array.isArray(v.loot)?v.loot.filter(x=>x&&typeof x.id==='string'&&['Armor','Ring','Amulet'].includes(x.slot)&&Number.isInteger(x.tier)&&x.tier>=0&&x.tier<=4).slice(0,60):[];v.spent=Math.max(0,Number(v.spent)||0);return v;}
 const old=JSON.parse(localStorage.getItem(legacyCampaignKey)||'{}'),records={};
 for(let i=0;i<TD.MAPS.length;i++)if(Number(old[i])>0){const lives=Math.min(15,Math.floor(old[i]));records[i+':normal']={lives,maxLives:15,stars:lives>=12?3:lives>=6?2:1};}
 return {records,talents:{power:0,wealth:0,sanctuary:0},spent:0};
 }catch{return {records:{},talents:{power:0,wealth:0,sanctuary:0},spent:0};}}
function saveProgress(p){try{localStorage.setItem(campaignKey,JSON.stringify(p));}catch{}}
const checkpointKey='play-earn-td-save-v1',checkpointBackupKey='play-earn-td-save-backup-v1';
const checkpointWarnings=new WeakMap();
function checkpoint(s){
 let encoded;
 try{
  encoded=TD.checkpointJSON(s);if(encoded===null)return;
  if(localStorage.getItem(checkpointKey)!==encoded)localStorage.setItem(checkpointKey,encoded);
 }catch{checkpointWarnings.set(s,'primary');return;}
 try{
  if(localStorage.getItem(checkpointBackupKey)!==encoded)localStorage.setItem(checkpointBackupKey,encoded);
  checkpointWarnings.delete(s);
 }catch{checkpointWarnings.set(s,'backup');}
}
function checkpointWarning(s,canRetry){
 const reason=checkpointWarnings.get(s);
 if(!reason||s.mode==='practice')return '';
 const message=reason==='primary'?
  'The latest battle checkpoint could not be saved. Keep the game open to avoid losing recent changes.':
  'The battle checkpoint is saved, but the backup copy could not be updated.';
 return '<div class="td-checkpoint-warning"><p id="td-save-warning" role="status">'+message+'</p>'+
  (canRetry&&s.phase==='build'?'<button class="td-mini" data-td-action="retryCheckpoint" aria-describedby="td-save-warning">Retry save</button>':'')+'</div>';
}
function decodeCheckpoint(raw){try{return TD.restore(JSON.parse(raw));}catch{return null;}}
function savedBattle(){
 try{
  const primary=localStorage.getItem(checkpointKey);
  // A cleared point is not a damaged point. Never revive a finished battle.
  if(primary===null||primary==='null')return null;
  const state=decodeCheckpoint(primary);
  if(state)return {state,recovered:false};
  const backup=decodeCheckpoint(localStorage.getItem(checkpointBackupKey));
  return backup?{state:backup,recovered:true}:null;
 }catch{return null;}
}
function resume(){return savedBattle()?.state??null;}
function clearCheckpoint(){
 try{localStorage.removeItem(checkpointKey);}
 catch{try{localStorage.setItem(checkpointKey,'null');}catch{}}
 try{localStorage.removeItem(checkpointBackupKey);}catch{}
}
const medals=p=>Object.values(p.records).reduce((n,r)=>n+(Number(r.stars)||0),0);
const balance=p=>Math.max(0,medals(p)-(Number(p.spent)||0));
function record(s){const p=progress(),k=s.map+':'+s.difficulty,r=p.records[k];if(!r||TD.stars(s)>r.stars||TD.stars(s)===r.stars&&s.lives>r.lives)p.records[k]={lives:s.lives,maxLives:s.maxLives,stars:TD.stars(s)};saveProgress(p);}
const cleared=(p,i)=>DIFFS.some(d=>p.records[i+':'+d]?.stars>0);
const unlocked=(p,i)=>i<3||cleared(p,i-1);
function talentCost(rank){return 2+rank;}
function train(p,key){const t=TD.TALENTS[key],rank=Number(p.talents[key]||0);if(!t||rank>=t.max||balance(p)<talentCost(rank))return false;p.talents[key]=rank+1;p.spent+=talentCost(rank);saveProgress(p);return true;}
const action=(id,t,extra='',disabled=false)=>'<button class="td-mini '+extra+'" data-td-action="'+id+'" '+(disabled?'disabled':'')+'>'+t+'</button>';
function heroPortrait(id,h,cl=''){
 const hero=HERO_LIST.includes(id),rows=hero?HERO_LIST:GUARDIAN_ROWS,row=rows.indexOf(id);
 const pos=row<0?0:row/Math.max(1,rows.length-1)*100;
 const atlas=row<0?'':';--unit-atlas:url('+artRoot()+(hero?'td-hero-atlas.svg':'td-guardian-atlas.svg')+');--unit-atlas-size:'+(hero?400:300)+'% '+rows.length*100+'%;--unit-atlas-position:0% '+pos+'%';
 return '<span class="td-unit-art td-unit-'+id+' '+(row>=0?'td-unit-atlas ':'')+cl+'" style="--unit:'+h.color+atlas+'" aria-hidden="true">'+
  '<span class="td-unit-symbol">'+h.symbol+'</span></span>';
}
const rarity=['Common','Rare','Epic','Legendary','Mythic'];
function profile(p,id){const v=p.heroes?.[id]||{};return {xp:Math.max(0,Number(v.xp)||0),gear:Math.max(0,Math.min(4,Math.floor(Number(v.gear)||0)))};}
const rankOf=v=>TD.heroRankProgress(v.xp).rank;
const lootSlots=['Armor','Ring','Amulet'];
function lootBag(p){return Array.isArray(p.loot)?p.loot:[];}
const REFINE_COSTS=[11,18,30,48];
function refineQuote(p,id){
 const item=lootBag(p).find(x=>x.id===id);
 if(!item||!Object.hasOwn(REFINE_COSTS,item.tier))return null;
 const cost=REFINE_COSTS[item.tier],balance=Math.max(0,Number(p.shards)||0);
 return {item,cost,balance,shortfall:Math.max(0,cost-balance)};
}
function refineGear(p,id,tier){
 const q=refineQuote(p,id);
 if(!q||q.item.tier!==tier||q.shortfall)return null;
 q.item.tier++;p.shards=q.balance-q.cost;saveProgress(p);return q.item;
}
function refinePreview(p,id){
 const q=refineQuote(p,id);
 if(!q)return '';
 const item=q.item,t=item.tier;
 return '<section class="td-craft-panel td-refine-preview" aria-label="Refine gear preview"><strong>'+rarity[t]+' '+item.slot+' → '+rarity[t+1]+' '+item.slot+'</strong>'+
  '<p>Equipment power: '+(t+1)+' → '+(t+2)+'. Your item stays '+(item.owner?'with its current hero':'unequipped')+'.</p>'+
  '<small>'+(q.shortfall?'Need '+q.shortfall+' more forge shards.':(q.balance-q.cost)+' forge shards left after refining.')+'</small>'+
  '<div><button class="td-mini" data-td-action="refineCancel">Cancel</button> <button class="td-mini" data-td-action="refineConfirm" data-td-item="'+E(id)+'" '+(q.shortfall?'disabled':'')+'>Refine · '+q.cost+' shards</button></div></section>';
}
const CRAFT_COSTS=[12,22];
function craftQuote(p,slot,tier){
 if(!lootSlots.includes(slot)||!Number.isInteger(tier)||!Object.hasOwn(CRAFT_COSTS,tier))return null;
 const balance=Math.max(0,Number(p.shards)||0),cost=CRAFT_COSTS[tier];
 return {slot,tier,balance,cost,full:lootBag(p).length>=60,shortfall:Math.max(0,cost-balance)};
}
function craftGear(p,slot,tier){
 const q=craftQuote(p,slot,tier);
 if(!q||q.full||q.shortfall)return null;
 const bag=lootBag(p),base='craft-'+Date.now().toString(36);
 let i=0,id;
 do{id=base+'-'+i++;}while(bag.some(item=>item.id===id));
 const item={id,slot,tier,owner:null};
 p.loot=[...bag,item];p.shards=q.balance-q.cost;saveProgress(p);return item;
}
function craftPanel(p,g){
 if(!g.tdCraftOpen)return '<button class="td-mini" data-td-action="craftToggle">Craft gear</button>';
 const slot=g.tdCraftSlot||'Armor',tier=g.tdCraftTier??0,q=craftQuote(p,slot,tier);
 if(!q)return '';
 const buttons=(values,value,action,label)=>values.map(x=>'<button class="td-mini" data-td-action="'+action+'" data-td-craft="'+x+'" aria-pressed="'+(value===x)+'">'+label(x)+'</button>').join('');
 const detail=q.full?'Inventory full. Free one slot before crafting.':q.shortfall?'Need '+q.shortfall+' more forge shards.':(q.balance-q.cost)+' forge shards left after crafting.';
 return '<section class="td-craft-panel" aria-label="Craft gear"><strong>Craft gear · '+q.balance+' forge shards</strong>'+
  '<div role="group" aria-label="Equipment slot">'+buttons(lootSlots,slot,'craftSlot',x=>x)+'</div>'+
  '<div role="group" aria-label="Gear rarity">'+buttons([0,1],tier,'craftTier',x=>rarity[x])+'</div>'+
  '<p>'+rarity[tier]+' '+slot+' · +'+(tier+1)+' equipment power. The new item starts unequipped.</p><p>'+detail+'</p>'+
  '<div><button class="td-mini" data-td-action="craftToggle">Close</button> <button class="td-mini" data-td-action="craftConfirm" '+(q.full||q.shortfall?'disabled':'')+'>Craft · '+q.cost+' shards</button></div></section>';
}
function lootDrop(p,s){
 if(s.kills<10)return {kind:'threshold'};
 if(lootBag(p).length>=60)return {kind:'full'};
 const roll=Math.random(),tier=roll<.015?4:roll<.06?3:roll<.2?2:roll<.5?1:0;
 const item={id:Date.now().toString(36)+'-'+Math.random().toString(36).slice(2,8),
  slot:lootSlots[Math.floor(Math.random()*3)],tier,owner:null};
 p.loot=lootBag(p);p.loot.push(item);
 return {kind:'dropped',item};
}
function equipLoot(p,id,hero){const bag=lootBag(p),item=bag.find(x=>x.id===id);if(!item)return false;if(item.owner===hero)item.owner=null;else{for(const x of bag)if(x.owner===hero&&x.slot===item.slot)x.owner=null;item.owner=hero;}saveProgress(p);return true;}
function salvageYield(item){return item&&!item.owner&&item.protected!==true?2*(item.tier+1):0;}
function salvageLoot(p,id){
 const item=lootBag(p).find(x=>x.id===id),reward=salvageYield(item);
 if(!reward)return 0;
 p.loot=lootBag(p).filter(x=>x.id!==id);p.shards=(Number(p.shards)||0)+reward;
 saveProgress(p);return reward;
}
function toggleLootProtection(p,id){
 const item=lootBag(p).find(x=>x.id===id);if(!item)return;
 if(item.protected===true)delete item.protected;else item.protected=true;
 saveProgress(p);
}
function equippedItem(p,hero,slot){
 return lootBag(p).reduce((best,x)=>x.owner===hero&&x.slot===slot&&(!best||x.tier>best.tier)?x:best,null);
}
const itemPower=x=>x?x.tier+1:0;
function lootBonus(p,hero){return lootSlots.reduce((n,slot)=>n+itemPower(equippedItem(p,hero,slot)),0);}
function gearSuggestions(p,hero){
 const bag=lootBag(p),changes=[];
 for(const slot of lootSlots){
  const current=equippedItem(p,hero,slot);
  const next=bag.reduce((best,x)=>!x.owner&&x.slot===slot&&(!best||x.tier>best.tier)?x:best,null);
  if(next&&itemPower(next)>itemPower(current)){
   changes.push({slot,previous:current?.id??null,previousTier:current?.tier??null,id:next.id,tier:next.tier,delta:itemPower(next)-itemPower(current)});
  }
 }
 return changes;
}
function applyGearSuggestions(p,hero,expected){
 const fresh=gearSuggestions(p,hero);
 if(!fresh.length||JSON.stringify(fresh)!==expected)return 0;
 const changed=new Set(fresh.map(x=>x.slot)),selected=new Set(fresh.map(x=>x.id));
 p.loot=lootBag(p).map(x=>selected.has(x.id)?{...x,owner:hero}:x.owner===hero&&changed.has(x.slot)?{...x,owner:null}:x);
 saveProgress(p);return fresh.length;
}
function gearSuggestionsPanel(p,hero,g){
 const changes=gearSuggestions(p,hero),open=g.tdGearPreview?.hero===hero;
 const preview=open?'<section class="td-craft-panel td-gear-suggestions" aria-label="Gear upgrade suggestions"><strong>Suggested gear · +'+changes.reduce((n,x)=>n+x.delta,0)+' power</strong>'+
  '<ul>'+changes.map(x=>'<li>'+x.slot+': '+(x.previousTier===null?'Empty':rarity[x.previousTier])+' → '+rarity[x.tier]+'</li>').join('')+'</ul>'+
  '<small>Only unequipped items are used. Replaced gear returns to your inventory.</small>'+
  '<div><button class="td-mini" data-td-action="gearSuggestCancel">Cancel</button> <button class="td-mini" data-td-action="gearSuggestApply" '+(!changes.length?'disabled':'')+'>Apply gear upgrades</button></div></section>':'';
 return open?preview:'<button class="td-mini" data-td-action="gearSuggest" '+(!changes.length?'disabled':'')+'>'+(changes.length?'Suggest gear upgrades':'No unequipped upgrade available')+'</button>';
}
const LOOT_FILTERS={all:'All gear',available:'Unequipped',mine:'On this hero'};
function inventory(p,hero,g){
 const {tdLootFilter:filter,tdPendingSalvage:pending,tdLootNotice:notice}=g;
 const bag=lootBag(p),slots=Object.fromEntries(lootSlots.map(slot=>[slot,equippedItem(p,hero,slot)]));
 const active=Object.hasOwn(LOOT_FILTERS,filter)?filter:'all';
 const items=bag.filter(x=>active==='all'||(active==='available'?!x.owner:x.owner===hero))
  .sort((a,b)=>Number(b.owner===hero)-Number(a.owner===hero)||b.tier-a.tier);
 const loadout=lootSlots.map(slot=>{
  const x=slots[slot];
  return '<li><strong>'+slot+'</strong><span>'+(x?rarity[x.tier]+' · +'+itemPower(x)+' power':'Empty')+'</span></li>';
 }).join('');
 const controls=Object.entries(LOOT_FILTERS).map(([key,label])=>
  '<button class="td-mini" data-td-action="lootFilter" data-td-filter="'+key+'" aria-pressed="'+(key===active)+'">'+label+'</button>').join('');
 const gear=items.map(x=>{
  const equipped=x.owner===hero,power=itemPower(x),delta=power-itemPower(slots[x.slot]);
  const comparison=equipped?'Equipped':delta>0?'+'+delta+' power if equipped':delta<0?delta+' power if equipped':'Same power if equipped';
  const owner=Object.hasOwn(TD.HEROES,x.owner)?TD.HEROES[x.owner].name:'Another hero';
  const locked=x.protected===true,reward=salvageYield(x),confirming=x.id===pending&&reward>0;
  const refine=g.tdRefine?.id===x.id&&g.tdRefine.tier===x.tier?refinePreview(p,x.id):'';
  const confirm=confirming?'<div class="td-salvage-review"><strong>Salvage '+rarity[x.tier]+' '+x.slot+' for '+reward+' forge shards?</strong>'+
   '<button class="td-mini" data-td-action="cancelSalvage">Cancel</button> <button class="td-mini td-salvage-confirm" data-td-action="confirmSalvage" data-td-item="'+E(x.id)+'">Confirm salvage</button></div>':'';
  return '<div class="td-loot-entry"><div class="td-training-row td-loot-row"><div><strong>'+rarity[x.tier]+' '+x.slot+'</strong><small>'+comparison+(x.owner&&!equipped?' · On '+owner:'')+(locked?' · Protected':'')+'</small></div>'+
   '<div class="td-loot-actions"><button class="td-mini" data-td-loot="'+E(x.id)+'">'+(equipped?'Remove':x.owner?'Transfer':'Equip')+'</button>'+
   '<button class="td-mini" data-td-action="lootProtect" data-td-item="'+E(x.id)+'" aria-pressed="'+locked+'">'+(locked?'Unprotect':'Protect')+'</button>'+
   (x.tier<rarity.length-1?'<button class="td-mini" data-td-action="refineStart" data-td-item="'+E(x.id)+'">Refine</button>':'')+
   '<button class="td-mini" data-td-salvage="'+E(x.id)+'" '+(!reward?'disabled':'')+'>Salvage</button></div></div>'+confirm+refine+'</div>';
 }).join('');
 return '<section class="td-training td-inventory" aria-label="Hero inventory"><h3>Inventory · '+bag.length+'/60</h3>'+
  '<ul class="td-loot-slots" aria-label="'+TD.HEROES[hero].name+' equipment">'+loadout+'</ul><div class="td-loot-filters" aria-label="Inventory filters">'+controls+'</div>'+
  '<div class="td-gear-tools">'+craftPanel(p,g)+gearSuggestionsPanel(p,hero,g)+'</div>'+(notice?'<small class="td-loot-notice" role="status">'+E(notice)+'</small>':'')+(gear||'<p class="muted">No gear in this view.</p>')+'</section>';
}
const quests=[['d','kills',100,5,'Defeat 100 enemies'],['d','wins',2,8,'Win 2 campaign missions'],['d','battles',3,4,'Complete 3 battles'],['w','kills',1000,30,'Defeat 1,000 enemies'],['w','wins',10,40,'Win 10 campaign missions'],['w','survival',20,25,'Reach survival wave 20'],['a','kills',5000,100,'Slayer: defeat 5,000 enemies'],['a','wins',50,100,'Conqueror: win 50 missions'],['a','survival',50,100,'Survivor: reach wave 50']];
function questState(p){const now=new Date(),day=now.toISOString().slice(0,10),monday=new Date(Date.UTC(now.getUTCFullYear(),now.getUTCMonth(),now.getUTCDate()-(now.getUTCDay()+6)%7)).toISOString().slice(0,10);p.quests=p.quests||{};for(const [k,stamp] of [['d',day],['w',monday],['a','all']])if(p.quests[k]?.stamp!==stamp)p.quests[k]={stamp,kills:0,wins:0,battles:0,survival:0,claimed:{}};return p.quests;}
function questBattle(p,s){const q=questState(p);for(const v of Object.values(q)){v.kills=(Number(v.kills)||0)+s.kills;v.battles=(Number(v.battles)||0)+1;if(s.phase==='won'&&s.mode!=='survival')v.wins=(Number(v.wins)||0)+1;if(s.mode==='survival')v.survival=Math.max(Number(v.survival)||0,Math.max(0,s.wave-1));}}
function claimQuest(p,i){const def=quests[i];if(!def)return false;const [k,key,target,reward]=def,v=questState(p)[k];if(v.claimed[i]||v[key]<target)return false;v.claimed[i]=true;p.shards=(Number(p.shards)||0)+reward;saveProgress(p);return true;}
function questPanel(p){const q=questState(p);return '<div class="td-training"><h3>Challenges</h3><small>Daily and weekly resets at 00:00 UTC · Forge shards only</small>'+quests.map(([k,key,target,reward,name],i)=>{const v=q[k],n=Math.min(target,v[key]);return '<div class="td-training-row"><div style="flex:1;min-width:0"><small>'+({d:'DAILY',w:'WEEKLY',a:'ACHIEVEMENT'}[k])+'</small><strong style="display:block">'+name+'</strong><div class="td-wave-progress"><i style="width:'+100*n/target+'%"></i></div><small>'+n+'/'+target+' · '+reward+' shards</small></div><button class="td-mini" data-td-quest="'+i+'" '+(v.claimed[i]||n<target?'disabled':'')+'>'+(v.claimed[i]?'Claimed':'Claim')+'</button></div>';}).join('')+'</div>';}
const skillDefs={attack:['Attack','+10% basic attack damage per rank'],magic:['Magic','+12% active skill power per rank'],support:['Support','-6% active skill cooldown per rank']};
function heroSkills(p,id){const v=p.skills?.[id]||{};return Object.fromEntries(Object.keys(skillDefs).map(k=>[k,Math.max(0,Math.min(5,Math.floor(Number(v[k])||0)))]));}
function skillPoints(p,id){return Math.max(0,rankOf(profile(p,id))-1-Object.values(heroSkills(p,id)).reduce((a,b)=>a+b,0));}
function trainSkill(p,id,k){if(!Object.hasOwn(skillDefs,k)||skillPoints(p,id)<1)return false;const v=heroSkills(p,id);if(v[k]>=5)return false;v[k]++;p.skills=p.skills||{};p.skills[id]=v;saveProgress(p);return true;}
function skillPanel(p,id){
 const v=heroSkills(p,id),points=skillPoints(p,id),permanent=profile(p,id);
 const h={type:id,rank:rankOf(permanent),level:1,gear:permanent.gear,loot:lootBonus(p,id),skills:v};
 const base=TD.heroCombatStats(h),fields={attack:'attackDamage',magic:'skillDamage',support:'skillCooldown'};
 const rows=Object.entries(skillDefs).map(([k,[name,desc]])=>{
  const field=fields[k],capped=v[k]>=5;
  const format=n=>n.toFixed(k==='support'?2:1)+(k==='support'?'s cooldown':' damage');
  const next=capped?null:TD.heroCombatStats({...h,skills:{...v,[k]:v[k]+1}})[field];
  return '<div class="td-training-row" data-td-mastery="'+k+'"><div><strong>'+name+' · '+v[k]+'/5</strong><small style="display:block">'+desc+'</small>'+
   '<small class="td-training-preview">'+format(base[field])+(next===null?' · Max rank':' → '+format(next))+'</small>'+
   '<div class="td-stars">'+('★'.repeat(v[k])+'☆'.repeat(5-v[k]))+'</div></div><button class="td-mini" data-td-skilltrain="'+k+'" '+(points<1||capped?'disabled':'')+'>Train</button></div>';
 }).join('');
 return '<section class="td-training" aria-label="Skill mastery"><h3>Skill mastery · '+points+' point'+(points===1?'':'s')+'</h3><small>Stats at the start of battle with your current gear, before armor or relics.</small>'+rows+'</section>';
}
function awardHero(s){
 if(!s.hero)return null;
 const p=progress(),id=s.hero.type,v=profile(p,id),before=rankOf(v);
 const earned=Math.min(3000,s.kills*2+(s.phase==='won'?100:0));
 p.heroes=p.heroes||{};v.xp+=earned;p.heroes[id]=v;const drop=lootDrop(p,s);questBattle(p,s);
 const killShards=Math.floor(s.kills/20),clearShards=s.phase==='won'?5:0;
 p.shards=(Number(p.shards)||0)+killShards+clearShards;
 saveProgress(p);
 return {id,earned,before,drop,killShards,clearShards,...TD.heroRankProgress(v.xp)};
}
function rankProgressMarkup(r){
 if(r.target===null)return '<small>Maximum permanent rank reached.</small>';
 return '<progress aria-label="Progress to the next permanent rank" value="'+(r.xp-r.start)+'" max="'+(r.target-r.start)+'"></progress>'+
  '<small>'+Math.ceil(r.remaining)+' XP to rank '+(r.rank+1)+'</small>';
}
function battleLootReceipt(r){
 const drop=r.drop;
 const item=drop.kind==='dropped'?'New gear: '+rarity[drop.item.tier]+' '+drop.item.slot
  :drop.kind==='full'?'Inventory full (60/60). No gear added.':'Defeat at least 10 enemies in a battle to earn gear.';
 return '<div class="td-battle-loot"><strong>'+item+'</strong><small>+'+(r.killShards+r.clearShards)+' forge shards · '+r.killShards+' from defeats'+
  (r.clearShards?' · '+r.clearShards+' victory bonus':'')+'</small></div>';
}
function rankReward(g){
 const r=g.tdRankReward;if(!r)return '';
 const ranks=r.rank-r.before;
 return '<section class="td-rank-progress td-rank-reward" aria-label="Permanent hero progress"><strong>'+TD.HEROES[r.id].name+' · +'+r.earned+' hero XP</strong>'+
  (ranks>0?'<p>Rank '+r.before+' → '+r.rank+' · +'+ranks+' mastery point'+(ranks===1?'':'s')+'</p>':'<p>Permanent rank '+r.rank+'/20</p>')+
  rankProgressMarkup(r)+battleLootReceipt(r)+'</section>';
}
function forgeOffer(p,id){
 const v=profile(p,id),from=v.gear;
 if(from>=rarity.length-1)return null;
 const loadout={type:id,rank:rankOf(v),level:1,gear:from,loot:lootBonus(p,id),skills:heroSkills(p,id)};
 const to=from+1,cost=10*to,balance=Math.max(0,Number(p.shards)||0);
 return {from,to,cost,balance,shortfall:Math.max(0,cost-balance),
  before:TD.heroCombatStats(loadout),after:TD.heroCombatStats({...loadout,gear:to})};
}
function forge(p,id,from){
 const offer=forgeOffer(p,id);
 if(!offer||offer.shortfall||offer.from!==from)return false;
 const v=profile(p,id);v.gear=offer.to;
 p.shards=offer.balance-offer.cost;p.heroes=p.heroes||{};p.heroes[id]=v;saveProgress(p);return true;
}
function equipmentPanel(p,id,g){
 const permanent=profile(p,id),offer=forgeOffer(p,id),open=offer&&g.tdForgePreview?.id===id&&g.tdForgePreview.from===offer.from;
 const format=n=>n.toFixed(1);
 const preview=open?'<div class="td-forge-preview" aria-label="Forge preview"><strong>'+rarity[offer.from]+' → '+rarity[offer.to]+'</strong>'+
  '<p>Attack: '+format(offer.before.attackDamage)+' → '+format(offer.after.attackDamage)+' damage</p>'+
  '<p>Active skill: '+format(offer.before.skillDamage)+' → '+format(offer.after.skillDamage)+' damage</p>'+
  '<small>'+(offer.shortfall?'Need '+offer.shortfall+' more forge shards.':(offer.balance-offer.cost)+' forge shards left after upgrade.')+'</small>'+
  '<div><button class="td-mini" data-td-action="forgeCancel">Cancel</button> <button class="td-mini" data-td-action="forgeConfirm" '+(offer.shortfall?'disabled':'')+'>Upgrade · '+offer.cost+' shards</button></div></div>':'';
 return '<section class="td-training card" aria-label="Hero equipment"><h3>Hero equipment</h3>'+
  '<div class="td-rank-progress"><strong>Permanent rank '+rankOf(permanent)+'/20 · '+permanent.xp+' XP</strong>'+rankProgressMarkup(TD.heroRankProgress(permanent.xp))+'</div>'+
  '<p>Equipment power '+lootBonus(p,id)+'/15</p>'+
  '<p>Weapon: '+rarity[permanent.gear]+' · '+(Number(p.shards)||0)+' forge shards</p>'+
  (g.tdForgeNotice?'<small class="td-loot-notice" role="status">'+E(g.tdForgeNotice)+'</small>':'')+
  (open?preview:offer?'<button class="btn secondary wide" data-td-action="forge">Preview forge upgrade</button>':'<small>Maximum weapon rarity</small>')+'</section>';
}
const FOREST_FIRE_NOTE='Burning enemies cannot regenerate from Spirit Forest’s terrain. Shaman healing still works.';
const TERRAIN_BRIEF={
 ice:'Enemies resist slows here, but hero freeze still works.',
 forest:'Enemies slowly regain health. Concentrate fire rather than spreading it.',
 void:'Armored enemies and the Void Lord start with extra shield.',
};
// Hand-drawn seals: one per realm, independent of the optional background art.
const REALM_SEALS=[
 'M4 6h16M2 9h20M7 9v11m10-11v11M5 14h14M10 3h4', // torii
 'M8 6h8l3 4v7l-3 3H8l-3-3v-7zM12 2v4m0 14v2M9 10v6m6-6v6', // lantern
 'M4 4l5 4-3 4 5 4-3 4m5-16 5 4-3 4 5 4-3 4', // current
 'M2 19l7-13 4 7 3-6 6 12zM7 10l2 2 2-2m4 1 1 2 2-2', // peaks
 'M12 21v-7m0 1C5 15 2 11 4 5c5 0 8 4 8 10zm0 0c7 0 10-4 8-10-5 0-8 4-8 10z', // leaves
 'M12 3l8 4v6c0 4-4 7-8 9-4-2-8-5-8-9V7zM12 7v10m-4-5h8', // shield
 'M4 14h16l-3 4H7zm8-11v11M7 7h10M2 21l4-1 4 1 4-1 4 1 4-1', // harbor
 'M12 2c2 4 5 6 5 9 1 0 2-1 2-2 4 7-1 13-7 13S2 17 5 11c1 2 2 2 3 2-1-5 4-7 4-11z', // ember
 'M3 3h18v18H3zm4 4h10v10H7v-5h5v2', // maze
 'M12 2l7 6-2 10-5 4-5-4L5 8zm0 0v20M5 8l7 7 7-7', // crystal
 'M3 20h18M5 20V11h4v9m2 0V5h5v15m2 0V9h3v11M13 2v3', // skyline
 'M4 17l-1-9 5 3 4-8 4 8 5-3-1 9zM4 20h16M12 8v5', // crown
 'M3 17h18M5 17v-4a7 7 0 0 1 14 0v4M12 5V2m-2 2h4M8 20h8', // observatory
 'M12 2v3m0 14v3M2 12h3m14 0h3M5 5l2 2m10 10 2 2M5 19l2-2M17 7l2-2M12 5a7 7 0 1 0 0 14 7 7 0 1 0 0-14zm0 3v4l3 2', // clockwork
 'M2 6q6-2 10 3 4-5 10-3v14q-6-2-10 2-4-4-10-2zM12 9v13M5 10l4 2m-4 2 4 2m10-6-4 2m4 2-4 2' , // archive
 'M12 2l3 7 7 3-7 3-3 7-3-7-7-3 7-3zM12 2v20M2 12h20M5 5l14 14M19 5 5 19' , // frostspire
 'M12 2l6 6-2 6 4 4-8 4-8-4 4-4-2-6zM12 5v14M8 13l4 5 4-5' , // emberglass
 'M12 2l8 5v10l-8 5-8-5V7zM4 7l8 7 8-7M12 14v8M8 5l4 4 4-4' , // prismforge
 'M3 19h18M4 19v-9h4v9m8 0v-9h4v9M8 10h8M12 2l2 4 4 1-4 2-2 4-2-4-4-2 4-1z' , // dawnwatch
 'M12 2a10 10 0 1 0 10 10A8 8 0 0 1 12 2zM16 3v6m-3-3h6M5 20h14', // lunarglass
 'M3 5l5 4 4-6 4 6 5-4-3 11H6L3 5zm3 14h12M9 19v3m6-3v3', // briarcrown
 'M12 2v13M8 6h8M4 11v6q0 3 8 5 8-2 8-5v-6M2 13l2-3 2 3m12 0 2-3 2 3M8 17l4 2 4-2', // abyssal
 'M4 7l3 5 5-8 5 8 3-5-2 13H6zM9 15a3 3 0 1 0 6 0 3 3 0 1 0-6 0', // coral
 'M4 21V12l4-6 4-4 4 4 4 6v9zM9 21v-6l3-4 3 4v6M12 5v3', // opal
 'M3 18l3-8 6-7 6 7 3 8-9 4zM6 18l6-6 6 6M12 3v9' // threefold
];
function realmSeal(i){
 const map=TD.MAPS[i],path=REALM_SEALS[i];if(!map||!path)return '';
 return '<span class="td-realm-seal" data-realm-seal="'+i+'" style="--seal-color:'+map.color+'" aria-hidden="true">'+
  '<svg viewBox="0 0 24 24" focusable="false" fill="none" stroke="currentColor" stroke-width="1.55" stroke-linecap="round" stroke-linejoin="round"><path d="'+path+'"/></svg></span>';
}
function realmRoster(map,open){
 let entries=new Map();
 for(let wave=1;wave<=TD.MAPS[map].waves;wave++){
  for(const type of TD.waveQueue(wave,map,'campaign')){
   if(TD.isBoss(type))continue;
   const e=entries.get(type)||{type,first:wave,last:wave,count:0};e.count++;e.last=wave;entries.set(type,e);
  }
 }
 const rows=[...entries.values()].sort((a,b)=>a.first-b.first||TD.ENEMIES[a.type].name.localeCompare(TD.ENEMIES[b.type].name));
 return '<section class="td-realm-roster" aria-label="Campaign enemy roster"><button class="td-mini" data-td-action="briefRoster" aria-expanded="'+open+'" aria-controls="td-realm-roster">'+(open?'Hide enemy roster':'Show enemy roster · '+rows.length+' types')+'</button>'+
 '<div id="td-realm-roster"'+(open?'':' hidden')+'>'+(open?'<small>Scheduled ordinary foes; summons and splits are not included.</small><ul>'+rows.map(e=>'<li data-realm-enemy="'+e.type+'"><strong style="color:'+TD.ENEMIES[e.type].color+'">'+TD.ENEMIES[e.type].symbol+' '+E(TD.ENEMIES[e.type].name)+'</strong><small>'+e.count+' total · Wave '+e.first+(e.last===e.first?'':'–'+e.last)+'</small></li>').join('')+'</ul>':'')+'</div></section>';
}
function terrainBrief(g,p,difficulty){
 if(!g.tdBriefOpen)return '';
 const i=Number.isInteger(g.tdBriefMap)?g.tdBriefMap:0,m=TD.MAPS[i];
 const battle=TD.create(i,{difficulty,talents:p.talents});
 const bosses=TD.campaignBosses(i);
 const layout=m.buildTerrain,terrain=layout&&TD.BUILD_TERRAIN[layout.kind];
 const routeLayout=m.pathTerrain,routeTerrain=routeLayout&&TD.PATH_TERRAIN[routeLayout.kind];
 const routeMarks=routeTerrain?routeLayout.cells.map(cell=>{
  const {x,y}=TD.xy(cell);
  return routeLayout.kind==='thaw'
   ?'<rect class="td-brief-path-mark" x="'+(x-.2)+'" y="'+(y-.2)+'" width=".4" height=".4" rx=".09" fill="'+routeTerrain.color+'"/>'
   :'<circle class="td-brief-path-mark" cx="'+x+'" cy="'+y+'" r=".21" fill="'+routeTerrain.color+'"/>';
 }).join(''):'';
 const terrainNotes=[TERRAIN_BRIEF[m.theme],m.burnStopsRegen&&FOREST_FIRE_NOTE,terrain&&terrain.symbol+' '+terrain.name+' · '+terrain.label+' for the guardian on that tile.',routeTerrain&&routeTerrain.symbol+' '+routeTerrain.name+' · '+routeTerrain.label+'.'].filter(Boolean);
 const marks=terrain?layout.cells.map(cell=>{const {x,y}=TD.xy(cell);if(layout.kind==='breaker')return '<path class="td-brief-terrain-mark" d="M '+x+' '+(y-.31)+' l .28 .15 v .18 q -.07 .18 -.28 .29 q -.21 -.11 -.28 -.29 v -.18 z" fill="'+terrain.color+'"/>';if(layout.kind==='lantern')return '<circle class="td-brief-terrain-mark" cx="'+x+'" cy="'+y+'" r=".24" fill="'+terrain.color+'"/>';return '<rect class="td-brief-terrain-mark" x="'+(x-.23)+'" y="'+(y-.23)+'" width=".46" height=".46" fill="'+terrain.color+'" transform="rotate(45 '+x+' '+y+')"/>';}).join(''):'';
 const finale=bosses.at(-1),finalePicks=finale?scoutRecommendations({groups:[{type:finale.type}]}):[];
 const [start,end]=[battle.path[0],battle.path.at(-1)];
 const route=battle.path.map(([x,y])=>(x+.5)+','+(y+.5)).join(' ');
 const bendCount=battle.path.slice(1,-1).filter(([x,y],n)=>battle.path[n][0]!==battle.path[n+2][0]&&battle.path[n][1]!==battle.path[n+2][1]).length;
 const badge=(v,color)=>'<circle cx="'+(v[0]+.5)+'" cy="'+(v[1]+.5)+'" r=".29" fill="'+color+'"/>';
 return '<section id="td-terrain-brief" class="td-terrain-brief" aria-label="Terrain briefing"><div class="td-brief-head">'+
 action('briefPrev','‹ Previous','',i===0)+'<h4>'+realmSeal(i)+'<span>Chapter '+(i+1)+' · '+m.name+'</span></h4>'+action('briefNext','Next ›','',i===TD.MAPS.length-1)+'</div>'+
 '<div class="td-brief-content"><svg viewBox="0 0 10 8" role="img" aria-label="Enemy route: '+bendCount+' bends from the blue gate to the gold shrine" style="--route:'+m.color+'">'+
 '<defs><pattern id="td-brief-grid" width="1" height="1" patternUnits="userSpaceOnUse"><path d="M 1 0 H 0 V 1" fill="none" stroke="#ffffff26" stroke-width=".06"/></pattern></defs><rect width="10" height="8" fill="url(#td-brief-grid)"/>'+
 '<polyline points="'+route+'"/>'+badge(start,'#a2efff')+badge(end,'#ffd081')+marks+routeMarks+'</svg>'+
 '<div><p><strong>'+battle.gold+' gold</strong> · '+battle.lives+' shrine lives · '+battle.totalWaves+' waves</p>'+
 '<p class="td-brief-difficulty"><strong>'+TD.DIFFICULTIES[difficulty].name+'</strong> · Enemy health '+Math.round(TD.DIFFICULTIES[difficulty].hp*100)+'% · speed '+Math.round(TD.DIFFICULTIES[difficulty].speed*100)+'%</p>'+
 (terrainNotes.length?terrainNotes.map(note=>'<p>'+note+'</p>').join(''):'<p>No realm modifier. Look for bends to cover more of the route.</p>')+
 '<p class="td-boss-forecast"><strong>Boss encounters</strong></p><ul class="td-boss-forecast-list">'+bosses.map(({wave,type})=>'<li>Wave '+wave+' · '+E(TD.ENEMIES[type].name)+'</li>').join('')+'</ul>'+
 (finalePicks.length?'<section class="td-finale-plan" aria-label="Final boss counters"><h4>Counter '+E(TD.ENEMIES[finale.type].name)+'</h4><ul>'+finalePicks.map(({type,why})=>'<li><strong>'+E(TD.TOWERS[type].name)+' · '+TD.TOWERS[type].cost+' gold</strong><small>'+E(why)+'</small></li>').join('')+'</ul></section>':'')+
 '<small>'+(unlocked(p,i)?'Unlocked':'Clear '+TD.MAPS[i-1].name+' to unlock')+'</small></div></div>'+realmRoster(i,!!g.tdBriefRoster)+'</section>';
}
const practiceKey=fixed=>fixed?'play-earn-td-fixed-training-records-v1':'play-earn-td-training-records-v1';
function trainingRecords(fixed){try{
 const raw=JSON.parse(localStorage.getItem(practiceKey(fixed))||'null'),records={};
 for(const scenario of Object.keys(TD.PRACTICE_SCENARIOS))for(const difficulty of DIFFS){
  const key=scenario+':'+difficulty,r=raw?.[key];
  if(Number.isInteger(r?.lives)&&Number.isInteger(r.maxLives)&&r.lives>0&&r.lives<=r.maxLives)
   records[key]={lives:r.lives,maxLives:r.maxLives};
 }
 return records;
 }catch{return {};}}
const trainingBest=(scenario,difficulty,fixed)=>trainingRecords(fixed)[scenario+':'+difficulty];
const trainingLabel=r=>Math.floor(100*r.lives/r.maxLives)+'% shrine health ('+r.lives+'/'+r.maxLives+')';
function saveTrainingBest(s){
 if(s.phase!=='won'||!Number.isInteger(s.lives)||!Number.isInteger(s.maxLives)||s.lives<=0||s.lives>s.maxLives)return false;
 const records=trainingRecords(s.fixedKit),key=s.scenario+':'+s.difficulty,previous=records[key];
 if(previous&&previous.lives*s.maxLives>=s.lives*previous.maxLives)return false;
 records[key]={lives:s.lives,maxLives:s.maxLives};
 try{localStorage.setItem(practiceKey(s.fixedKit),JSON.stringify(records));return true;}catch{return false;}
}
const dailyKey='play-earn-td-daily-training-v1';
const dailyScenarios=['mixed','rush','shields','lanterns'];
function todayDrill(now=new Date()){
 const day=Math.floor(Date.UTC(now.getFullYear(),now.getMonth(),now.getDate())/86400000);
 const slot=(day%8+8)%8;
 return {day,scenario:dailyScenarios[slot%4],difficulty:slot<4?'normal':'hard'};
}
function dailyBest(day){try{
 const r=JSON.parse(localStorage.getItem(dailyKey)||'null');
 return r?.day===day&&Number.isInteger(r.lives)&&Number.isInteger(r.maxLives)&&r.lives>0&&r.lives<=r.maxLives?r:null;
 }catch{return null;}}
function saveDailyBest(s){
 if(s.phase!=='won'||s.dailyDay!==todayDrill().day||!Number.isInteger(s.lives)||s.lives<=0||s.lives>s.maxLives)return false;
 const previous=dailyBest(s.dailyDay);
 if(previous&&previous.lives*s.maxLives>=s.lives*previous.maxLives)return false;
 try{localStorage.setItem(dailyKey,JSON.stringify({day:s.dailyDay,lives:s.lives,maxLives:s.maxLives}));return true;}
 catch{return false;}
}
function dailyPanel(){
 const current=todayDrill(),choice=TD.PRACTICE_SCENARIOS[current.scenario],best=dailyBest(current.day);
 return '<section class="td-daily-panel" aria-labelledby="td-jump-daily"><h3 id="td-jump-daily" tabindex="-1">Daily drill</h3>'+
  '<p>'+choice.name+' · '+TD.DIFFICULTIES[current.difficulty].name+' · '+TD.HEROES[choice.hero].name+' fixed kit</p>'+
  '<p><small>Bonus objective: '+TD.PRACTICE_GOALS[current.scenario]+'</small></p>'+
  '<p class="td-daily-best">'+(best?'Today’s best: '+trainingLabel(best):'No clear today.')+'</p>'+
  '<small>Changes at local midnight. Offline, no campaign rewards.</small>'+
  '<button class="btn outline wide" data-td-action="dailyPractice" data-td-day="'+current.day+'">Play daily drill</button></section>';
}
function trainingResult(s,g){
 const objective=TD.practiceObjective(s),daily=Number.isInteger(s.dailyDay),best=daily?dailyBest(s.dailyDay):trainingBest(s.scenario,s.difficulty,s.fixedKit);
 return (daily?'<p>Daily drill'+(s.dailyDay!==todayDrill().day?' · Day ended':'')+'</p>':'')+'<p>Practice only. No permanent rewards or saved campaign changes.</p>'+
  (objective?'<p class="td-practice-result"><strong>'+(objective.complete?'Bonus objective complete':'Bonus objective not completed')+'</strong> · '+E(objective.detail)+'</p>':'')+
  (best?'<p class="td-training-best">'+(g.tdNewTrainingBest?'New personal best: ':'Personal best: ')+trainingLabel(best)+'</p>':'');
}
const DRILL_CATEGORIES=Object.freeze({all:'All',basics:'Basics',tactics:'Tactics',bosses:'Bosses'});
const DRILL_STATUS=Object.freeze({any:'Any record',uncleared:'Not cleared',cleared:'Cleared',perfect:'Perfect shrine'});
const DRILL_GROUPS=Object.freeze({mixed:'basics',rush:'basics',shields:'basics',lanterns:'basics',forest:'tactics',galeRun:'tactics',jadeBastion:'tactics',moonlitSiege:'tactics',mistHarbor:'tactics',cinderForge:'tactics',runeWatch:'tactics',windGate:'tactics',hourglassRun:'tactics',silentArchive:'tactics',anchorBreak:'tactics',mirrors:'bosses',tempestTrial:'bosses',sovereignTrial:'bosses',mistTrial:'bosses',astralTrial:'bosses',clockworkTrial:'bosses',archiveTrial:'bosses',frostspireTrial:'bosses',chillFormation:'tactics',rimeForge:'tactics',emberglassTrial:'bosses',glassworks:'tactics',lastStand:'tactics',moonwatch:'tactics',lotusRelay:'tactics',briarGrove:'tactics',thornRun:'tactics',undertowRelay:'tactics',riptideRun:'tactics',coralChoir:'tactics',oathWatch:'tactics',beaconNetwork:'tactics',opalEtching:'tactics',opalVanguard:'tactics',twilightForge:'tactics',lunarTrial:'bosses',briarTrial:'bosses',abyssTrial:'bosses',reefTrial:'bosses',sphinxTrial:'bosses',oracleTrial:'bosses',solarTrial:'bosses',prismforgeTrial:'bosses'});
function createSelectedPractice(g){
 const p=progress(),id=g.tdHero||'akira',scenario=g.tdPracticeScenario||'mixed',choice=TD.PRACTICE_SCENARIOS[scenario];
 return TD.create(choice.map,{mode:'practice',scenario,fixedKit:!!g.tdPracticeFixed,difficulty:g.tdDifficulty||'normal',hero:id,talents:p.talents,rank:rankOf(profile(p,id)),gear:profile(p,id).gear,loot:lootBonus(p,id),skills:heroSkills(p,id)});
}
function drillMatches(id,query){
 const drill=TD.PRACTICE_SCENARIOS[id];if(!drill)return false;
 const hay=guardianSearchText(drill.name+' '+TD.HEROES[drill.hero].name+' '+drill.tip+' '+TD.PRACTICE_GOALS[id]);
 return guardianSearchText(query).split(/\s+/).filter(Boolean).every(word=>hay.includes(word));
}
function filterDrillSearch(g,value){
 if(!g||g.td)return;g.tdDrillQuery=String(value||'').slice(0,80);
 const cards=root.document?.querySelectorAll?.('.td-drill-grid [data-td-drill]')||[];let count=0;
 for(const card of cards){card.hidden=!drillMatches(card.dataset.tdDrill,g.tdDrillQuery);if(!card.hidden)count++;}
 const selected=TD.PRACTICE_SCENARIOS[g.tdPracticeScenario||'mixed'];
 const status=root.document?.getElementById('td-drill-search-count');if(status)status.textContent=count+' of '+Object.keys(TD.PRACTICE_SCENARIOS).length+' drills · Selected: '+selected.name;
 const empty=root.document?.getElementById('td-drill-search-empty');if(empty)empty.hidden=count>0;
}
function practicePanel(g){
 const id=g.tdPracticeScenario||'mixed',choice=TD.PRACTICE_SCENARIOS[id],fixed=!!g.tdPracticeFixed,diff=g.tdDifficulty||'normal',records=trainingRecords(fixed),best=records[id+':'+diff];
 const start=createSelectedPractice(g);
 const category=Object.hasOwn(DRILL_CATEGORIES,g.tdDrillCategory)?g.tdDrillCategory:'all',status=Object.hasOwn(DRILL_STATUS,g.tdDrillStatus)?g.tdDrillStatus:'any';
 const entries=Object.entries(TD.PRACTICE_SCENARIOS).filter(([key])=>{if(category!=='all'&&DRILL_GROUPS[key]!==category)return false;const r=records[key+':'+diff];return status==='any'||(status==='uncleared'?!r:status==='cleared'?!!r:!!r&&r.lives===r.maxLives);});
 const query=g.tdDrillQuery||'',matched=entries.filter(([key])=>drillMatches(key,query));
 const buttons=entries.map(([key,drill])=>
  '<button class="td-mini" data-td-action="practiceDrill" data-td-drill="'+key+'" aria-pressed="'+(key===id)+'"'+(drillMatches(key,query)?'':' hidden')+'>'+drill.name+'</button>').join('');
 return '<section class="td-practice-panel" aria-labelledby="td-jump-training"><h3 id="td-jump-training" tabindex="-1">Training Grounds</h3>'+
 '<div class="td-drill-filters" role="group" aria-label="Training categories">'+Object.entries(DRILL_CATEGORIES).map(([key,label])=>'<button class="td-mini" data-td-drill-category="'+key+'" aria-pressed="'+(key===category)+'">'+label+'</button>').join('')+'</div>'+
 '<div class="td-drill-filters td-drill-status" role="group" aria-label="Training record filter">'+Object.entries(DRILL_STATUS).map(([key,label])=>'<button class="td-mini" data-td-drill-status="'+key+'" aria-pressed="'+(key===status)+'">'+label+'</button>').join('')+'</div>'+
 '<div class="td-guardian-search"><label for="td-drill-query">Search training</label><div><input id="td-drill-query" data-td-drill-search type="search" maxlength="80" placeholder="Drill, hero or objective" value="'+E(query)+'"><button class="td-mini" data-td-action="clearDrillQuery">Clear</button></div></div>'+
 '<p class="td-drill-selection" id="td-drill-search-count" role="status">'+matched.length+' of '+Object.keys(TD.PRACTICE_SCENARIOS).length+' drills · Selected: '+E(choice.name)+'</p><div class="td-drill-grid">'+buttons+'</div><small class="td-drill-empty" id="td-drill-search-empty"'+(matched.length?' hidden':'')+'>No drills match the filters or search. Change the kit, difficulty, filter or query.</small>'+
  '<div aria-label="Training loadout"><button class="td-mini" data-td-action="practiceKit" data-td-kit="own" aria-pressed="'+!fixed+'">My loadout</button><button class="td-mini" data-td-action="practiceKit" data-td-kit="fixed" aria-pressed="'+fixed+'">Fixed kit</button></div>'+
  '<section class="td-training-start" aria-label="Training starting conditions"><strong>'+TD.MAPS[choice.map].name+' · '+choice.gold+' base training gold · 3 waves</strong><div><span><b id="td-training-gold">'+start.gold+'</b> Gold</span><span><b id="td-training-shrine">'+start.maxLives+'</b> Shrine</span><span><b id="td-training-hero">'+TD.HEROES[start.hero.type].name+' · Rank '+start.hero.rank+'</b> Hero</span></div><small>Actual starting conditions · '+TD.DIFFICULTIES[start.difficulty].name+' · '+(fixed?'Fixed kit':'My loadout')+'</small></section><small>'+choice.tip+'</small>'+
  '<p><small>Bonus objective: '+TD.PRACTICE_GOALS[id]+'</small></p>'+
  (fixed?'<p><small>Fixed kit: '+TD.HEROES[choice.hero].name+' at rank 1, no campaign bonuses.</small></p>':'')+
  '<p class="td-training-best">'+(best?'Personal best: '+trainingLabel(best):'No clear recorded on this difficulty.')+'</p>'+
  '<button class="btn outline wide" data-td-action="practice">Start training</button></section>';
}
const MODE_TARGETS=Object.freeze({
 campaign:'td-jump-campaign',training:'td-jump-training',daily:'td-jump-daily',
 endless:'td-jump-endless',resume:'td-jump-resume',hero:'td-jump-hero',guides:'td-jump-guides'
});
const savedBattleName=s=>s.mode==='survival'?'Endless War':TD.MAPS[s.map].name;
function modeShortcuts(diff,saved){
 const today=todayDrill();
 const modes=[
  ['campaign','◇','Campaign',TD.MAPS.length+' realms'],
  ['training','✦','Training Grounds',Object.keys(TD.PRACTICE_SCENARIOS).length+' drills'],
  ['daily','☾','Daily drill',TD.PRACTICE_SCENARIOS[today.scenario].name],
  ['endless','∞','Endless War',TD.DIFFICULTIES[diff].name+' difficulty'],
  ['hero','⚔','Hero loadout',HERO_LIST.length+' heroes'],
  ['guides','✧','Guardian guide',Object.keys(TD.TOWERS).length+' guardians']
 ];
 if(saved)modes.unshift(['resume','▶','Saved battle',savedBattleName(saved)+' · Wave '+(saved.wave+1)]);
 return '<section class="td-mode-shortcuts" aria-label="Shadow Siege modes">'+modes.map(([id,icon,title,detail])=>
  '<button class="td-mode-link td-mode-'+id+'" data-td-jump="'+id+'" aria-controls="'+MODE_TARGETS[id]+'">'+
  '<span class="td-mode-icon" aria-hidden="true">'+icon+'</span><span><strong>'+title+'</strong><small>'+detail+'</small></span></button>').join('')+'</section>';
}
function resumeCard(point){
 const s=point?.state;
 if(!s)return '';
 const rows=[
  ['Hero',s.hero?TD.HEROES[s.hero.type].name:'None'],['Difficulty',TD.DIFFICULTIES[s.difficulty].name],
  ['Guardians',s.towers.length],['Shrine',s.lives+'/'+s.maxLives],['Battle gold',s.gold]
 ];
 return '<section class="td-resume-card" aria-label="Saved battle details"><div class="td-resume-heading">'+
  '<strong>'+(point.recovered?'Local backup available':'Saved battle')+'</strong><small>'+savedBattleName(s)+' · Wave '+(s.wave+1)+'</small></div>'+
  '<dl>'+rows.map(([label,value])=>'<div><dt>'+label+'</dt><dd>'+value+'</dd></div>').join('')+'</dl>'+
  '<p id="td-resume-note">'+(point.recovered?'The main save could not be read. This copy returns you to preparation.':'Resume in preparation, before the next wave.')+'</p>'+
  '<button class="btn wide" id="td-jump-resume" data-td-action="resume" aria-describedby="td-resume-note">'+
   (point.recovered?'Resume backup: ':'Resume ')+savedBattleName(s)+' · Wave '+(s.wave+1)+'</button></section>';
}
function replacementSnapshot(point){
 return point?{battle:TD.checkpointJSON(point.state),recovered:point.recovered}:null;
}
function newBattleReview(g,point){
 const pending=g.tdNewBattle;
 if(!pending)return '';
 const next=pending.mode==='survival'?'Endless War':TD.MAPS[pending.map].name;
 const current=point?.state;
 const saved=current?(point.recovered?'Backup: ':'')+savedBattleName(current)+' · Wave '+(current.wave+1):'No readable saved battle';
 return '<section class="td-exit-review td-replace-review" aria-labelledby="td-replace-title">'+
  '<strong id="td-replace-title">Start a new battle?</strong>'+
  '<p><b>Saved:</b> '+saved+'</p><p><b>New:</b> '+next+' · '+TD.DIFFICULTIES[g.tdDifficulty||'normal'].name+'</p>'+
  '<p>'+(pending.changed?'The saved battle changed. Review it again before continuing.':'Starting replaces the battle checkpoint. Your campaign progress stays.')+'</p>'+
  '<div>'+action('keepCheckpoint','Keep current save')+action('replaceCheckpoint','Start new battle')+'</div></section>';
}
function focusBattleControl(selector){
 root.queueMicrotask?.(()=>{
  const node=root.document?.querySelector(selector);
  node?.focus({preventScroll:true});node?.scrollIntoView({block:'center',behavior:'instant'});
 });
}
function startBattle(g,map,mode,p){
 const hero=g.tdHero||'akira',v=profile(p,hero);
 g.td=TD.create(map,{mode,difficulty:g.tdDifficulty||'normal',hero,talents:p.talents,
  rank:rankOf(v),loot:lootBonus(p,hero),gear:v.gear,skills:heroSkills(p,hero)});
 g.tdType='blade';g.tdCell=null;g.tdMode='build';g.finished=false;g.awarded=false;g.score=0;
}
function queueReplacement(g,map,mode){
 const point=savedBattle();
 if(g.td||!point)return false;
 g.tdNewBattle={map,mode,snapshot:replacementSnapshot(point)};
 focusBattleControl('[data-td-action="keepCheckpoint"]');return true;
}
function focusMode(g,id){
 const battleTargets={field:'td-battlefield-jump',roster:'td-roster-jump'};
 const targets=g.td&&!g.finished?battleTargets:!g.td&&!g.tdTalentTab?MODE_TARGETS:null;
 if(!targets||!Object.hasOwn(targets,id))return false;
 const target=root.document?.getElementById(targets[id]);if(!target)return false;
 target.focus({preventScroll:true});target.scrollIntoView({block:'start',behavior:'instant'});return true;
}
// Keep the portable format separate from browser storage and arcade account/reward data.
function campaignExport(p){
 const int=(value,min=0,max=Number.MAX_SAFE_INTEGER)=>Number.isSafeInteger(value)?Math.max(min,Math.min(max,value)):min;
 const records={};
 for(let i=0;i<TD.MAPS.length;i++)for(const diff of DIFFS){
  const id=i+':'+diff,r=p.records[id];
  if(!r||!Number.isSafeInteger(r.stars)||r.stars<1||r.stars>3||!Number.isSafeInteger(r.maxLives)||
     !Number.isSafeInteger(r.lives)||r.lives<1||r.lives>r.maxLives)continue;
  records[id]={lives:r.lives,maxLives:r.maxLives,stars:r.stars};
 }
 const talents=Object.fromEntries(Object.entries(TD.TALENTS).map(([id,t])=>[id,int(p.talents[id],0,t.max)]));
 const exportHeroes=HERO_LIST.filter(id=>!['sora','hana','mira','aiko'].includes(id)||Object.hasOwn(p.heroes||{},id)||Object.hasOwn(p.skills||{},id)||lootBag(p).some(item=>item.owner===id));
 const heroes=Object.fromEntries(exportHeroes.map(id=>{
  const v=profile(p,id);
  return [id,{xp:int(v.xp),gear:v.gear}];
 }));
 const skills=Object.fromEntries(exportHeroes.map(id=>[id,heroSkills(p,id)]));
 const seen=new Set(),loot=[];
 for(const item of lootBag(p).slice(0,60)){
  if(typeof item?.id!=='string'||!/^[a-z0-9-]{1,64}$/.test(item.id)||seen.has(item.id)||
     !lootSlots.includes(item.slot)||!Number.isInteger(item.tier)||item.tier<0||item.tier>4)continue;
  seen.add(item.id);
  loot.push({id:item.id,slot:item.slot,tier:item.tier,owner:HERO_LIST.includes(item.owner)?item.owner:null,protected:item.protected===true});
 }
 const survival=Object.fromEntries(DIFFS.map(id=>[id,int(p.survival?.[id])]));
 const challenges={};
 for(const kind of ['d','w','a']){
  const q=p.quests?.[kind];
  if(!q||(kind==='a'?q.stamp!=='all':typeof q.stamp!=='string'||!/^\d{4}-\d{2}-\d{2}$/.test(q.stamp)))continue;
  const claimed={};
  quests.forEach(([group],i)=>{if(group===kind&&q.claimed?.[i]===true)claimed[i]=true;});
  challenges[kind]={stamp:q.stamp,kills:int(q.kills),wins:int(q.wins),battles:int(q.battles),survival:int(q.survival),claimed};
 }
 return JSON.stringify({format:'shadow-siege-campaign',version:1,
  campaign:{records,talents,spent:int(p.spent),heroes,skills,loot,shards:int(p.shards),survival,quests:challenges}});
}
const campaignTextLimit=32768;
const isRecord=value=>!!value&&typeof value==='object'&&!Array.isArray(value);
function sameBackupShape(expected,received){
 if(Array.isArray(expected))return Array.isArray(received)&&expected.length===received.length&&
  expected.every((value,i)=>sameBackupShape(value,received[i]));
 if(!isRecord(expected))return expected===received;
 return isRecord(received)&&Object.keys(expected).length===Object.keys(received).length&&
  Object.keys(expected).every(key=>Object.hasOwn(received,key)&&sameBackupShape(expected[key],received[key]));
}
function inspectCampaignBackup(text){
 if(typeof text!=='string'||!text.trim())return {error:'Paste a campaign backup first.'};
 if(text.length>campaignTextLimit)return {error:'This backup is too large.'};
 let raw;
 try{raw=JSON.parse(text);}catch{return {error:'Could not read this backup. Check that you copied all the text.'};}
 if(!isRecord(raw)||raw.format!=='shadow-siege-campaign')return {error:'This is not a Shadow Siege campaign backup.'};
 if(raw.version!==1)return {error:'This backup format version is not supported.'};
 const p=raw.campaign;
 try{
  if(isRecord(p)&&isRecord(p.records)&&isRecord(p.talents)){
   const normalized=JSON.parse(campaignExport(p));
   if(sameBackupShape(normalized,raw))return {campaign:normalized.campaign};
  }
 }catch{} // A malformed backup can also fail a conversion to an expected primitive.
 return {error:'This backup contains missing or invalid campaign data.'};
}
function restoreUnavailable(){
 try{
  if([campaignKey,legacyCampaignKey,checkpointKey,checkpointBackupKey].some(key=>localStorage.getItem(key)!==null)){
   return 'This installation already has a campaign or battle save. It will not be overwritten.';
  }
  return '';
 }catch{return 'Local storage is unavailable. No changes were made.';}
}
function writeCampaignRestore(campaign){
 const unavailable=restoreUnavailable();
 if(unavailable)return {notice:unavailable,success:false};
 try{
  // One write only. Existing saves are never deleted or replaced during restore.
  localStorage.setItem(campaignKey,JSON.stringify(campaign));
  return {notice:'Campaign restored. Your gear and progress are now available here.',success:true};
 }catch{return {notice:'Could not save this campaign. Your current game was not changed.',success:false};}
}
function backupReview(review,allowRestore){
 if(!review)return '';
 const p=review.campaign;
 if(!p)return '<p role="status">'+E(review.error)+'</p>';
 const realms=new Set(Object.keys(p.records).map(key=>key.split(':')[0])).size;
 return '<div role="status" class="td-backup-summary"><strong>Backup verified</strong>'+
  '<p>'+realms+' realms cleared · '+medals(p)+' medals · '+p.loot.length+' gear items</p>'+
  '<p>No changes were made to your current game.</p></div>'+
  (allowRestore?'': '<p>'+E(restoreUnavailable())+'</p>');
}
function restorePanel(g){
 const candidate=g.tdRestoreCandidate, result=g.tdRestoreResult;
 if(!candidate)return '<p role="status">'+E(result.notice)+'</p>'+
  '<button class="td-mini" data-td-action="showCampaignExport">Back to export</button>';
 return backupReview({campaign:candidate},true)+
  '<p>This will restore the verified campaign to this installation only. Saved battles and arcade coins are not included.</p>'+
  (result?'<p role="alert">'+E(result.notice)+'</p>':'')+
  '<button class="td-mini" data-td-action="cancelCampaignRestore">Cancel</button>'+
  '<button class="td-mini" data-td-action="confirmCampaignRestore">Confirm campaign restore</button>';
}
function selectCampaignText(field){
 field.focus({preventScroll:true});field.select();
}
async function writeCampaignClipboard(field){
 try{
  const clipboard=root.navigator?.clipboard;
  if(typeof clipboard?.writeText==='function'){
   await clipboard.writeText(field.value);return true;
  }
  selectCampaignText(field);
  return root.document?.execCommand?.('copy')===true;
 }catch{return false;}
}
function exportPanel(p,g){
 const open=!!g.tdExportOpen;
 return '<section class="td-save-export" aria-label="Campaign backup">'+
  '<button class="td-mini" data-td-action="exportCampaign" aria-controls="td-export-panel" aria-expanded="'+open+'">'+
  (open?'Close backup':'Campaign backup')+'</button>'+
  '<div id="td-export-panel"'+(open?'':' hidden')+'>'+(open?
   '<p>Backups include progression and gear, not your active battle, drill records or arcade coins.</p>'+
   (g.tdBackupMode==='restore'?restorePanel(g):g.tdBackupMode==='review'?
    '<p>You can verify any compatible backup here. Restore it before starting a battle in this installation.</p>'+
    '<label for="td-review-text">Paste campaign backup</label>'+
    '<textarea id="td-review-text" rows="4" spellcheck="false" maxlength="'+campaignTextLimit+'"></textarea>'+
    '<button class="td-mini" data-td-action="reviewCampaignBackup">Verify backup</button>'+
    backupReview(g.tdBackupReview,!restoreUnavailable())+
    (g.tdBackupReview?.campaign&&!restoreUnavailable()?'<button class="td-mini" data-td-action="prepareCampaignRestore">Prepare restore</button>':'')+
    '<button class="td-mini" data-td-action="showCampaignExport">Back to export</button>':
    '<p>Copy this text and keep it somewhere safe. Nothing is uploaded.</p>'+
    '<label for="td-export-text">Campaign backup text</label>'+
    '<textarea id="td-export-text" rows="4" readonly spellcheck="false">'+E(campaignExport(p))+'</textarea>'+
    '<button class="td-mini" data-td-action="copyCampaignExport">Copy campaign backup</button>'+
    '<p id="td-copy-result" role="status"></p>'+
    '<button class="td-mini" data-td-action="selectExport">Select backup text</button>'+
    '<button class="td-mini" data-td-action="showBackupReview">Check a backup</button>'):'')+
  '</div></section>';
}
const CODEX_TIPS={
 phantom:['Resistant','Nearly ignores normal slowing. Prioritize sustained damage and freeze.'],
 titan:['Armored','Heavy armor and shields absorb attacks. Use Spirit Archer and Prism Scribe.'],
 scout:['Basic','Fast sword strikes and inexpensive Blade Guardians cover early groups.'],
 swift:['Swift','High movement speed. Slow them near corners with Frost Mage or Lotus Bell.'],
 armor:['Armored','Reduces normal damage. Use piercing attacks from Spirit Archer.'],
 shield:['Shielded','A separate shield absorbs damage. Prism Scribe breaks shields faster.'],
 healer:['Support','Restores nearby allies. A guardian set to Healers intercepts the Shaman.'],
 wraith:['Resistant','Partially resists slow. Long-range attacks cover more of its route.'],
 warden:['Support','Reduces nearby allies’ normal damage by '+Math.round(TD.WARD_REDUCTION*100)+'%. Freeze it or silence its links with Prism Scribe.'],
 husk:['Splitter','Splits into two fast fragments unless burning at defeat. Use Ember Witch or Akira.'],
 splinter:['Summoned','Fragile but quick; finish the pair using area damage. No extra bounty.'],
 empress:['Boss','Summons two Crown Reflections at 60% health. Remove both to break her protection.'],
 reflection:['Summoned','Protects the Empress from '+Math.round(TD.MIRROR_REDUCTION*100)+'% of normal damage. Clear it with area damage or First priority.'],
 hound:['Swift','Sprints 50% faster at half health unless slowed or frozen. Use Frost Mage, Lotus Bell or Yuki.'],
 rime:['Cold armor','Takes 35% less normal damage while slowed or frozen, unless burning. Combine chilled attackers with Ember Witch to melt its armor.'],
 lattice:['Formation','Takes 25% less normal damage while a non-boss, non-Lattice ally is within 1.05 tiles. Isolate with knockback, freeze it with Yuki or use a piercing hero skill.'],
 devourer:['Range dispel','Survival from wave 156. Every three seconds, consumes active Beacon Weave range bonuses on guardians within 1.7 tiles. Does not alter base range, terrain, auras or attack cooldowns. Freeze or silence the Devourer to pause the pulse; you can reapply Beacon Weave afterwards.'],
 opal:['Skill ward','Survival from wave 142. The first hero skill hit deals 60% less damage and consumes its Opal Ward permanently. Normal guardian and hero attacks deal full damage; status effects still apply.'],
 siren:['Range disruptor','Survival from wave 130. Coral Siren reduces guardian attack range by 25% within 1.6 tiles. Multiple Sirens do not stack. Freeze or silence it, or deploy Pearl Sentinel; hero attacks, guardian damage and support auras are unchanged.'],
 undertow:['Movement disruptor','Survival from wave 120. While within 1.5 tiles, the hero movement cooldown recovers at 65% speed. Multiple Eels do not stack. Freeze or silence the Eel, or move away. Basic attacks and active skill recovery are unchanged.'],
 thorncharger:['Shell sprint','Survival from wave 110. Once its first shield breaks, sprints 60% faster for two seconds. Slow or freeze it to stop or prevent the sprint; repairing the shield ends it, and it never triggers twice.'],
 briar:['Shield gift','Survival from wave 100. When defeated, grants a 40-point shield to up to three nearby ordinary escorts without shield capacity within 1.5 tiles. Existing shields, bosses and summons are unaffected. Freeze or silence the Herald before its defeat to prevent the gift.'],
 purifier:['Status cleanse','Survival from wave 90. Every 2.8 seconds removes burning and slow from nearby ordinary allies within 1.5 tiles. Does not remove freeze, damage marks or shields. Freeze or silence with Seal Monk to stop the pulse.'],
 stalker:['Phase veil','Survival from wave 80. Once below 55% health, cannot be selected by normal guardian attacks for 1.4 seconds. Basic hero attacks, hero skills, burns and splash attacks can still hit the Stalker. Moon Beacon passively ends the veil within 1.8 tiles.'],
 ram:['Shrine breaker','Survival from wave 70. Deals 4 shrine damage if any shield remains when it reaches the shrine, or 2 after its shield breaks. Use Prism Scribe or Rift Hammer.'],
 glassmender:['Shield repair','Every 2.4 seconds, repairs 20% of maximum shield for nearby ordinary allies within 1.6 tiles. Never creates shields or repairs bosses. Freeze or silence with Seal Monk. Obsidian Needle blocks repair on marked escorts for 3 seconds, including depleted shields.'],
 nullscribe:['Disruptor','Every 2.2 seconds, removes Ren, Harmony Harp, Runic Quill and Moon Etcher damage marks from nearby non-boss allies within 1.6 tiles. Freezing pauses its pulse. Slows, burns and other effects stay. An expended Opal Ward never returns.'],
 ink:['Veiled','Takes 40% less direct guardian damage under its ink veil. Two normal hero attacks permanently disperse it. Active hero skills and periodic burn are not reduced.'],
 hourglass:['Swift','Every four seconds it winds up for a 65% faster dash lasting 1.1 seconds. A slow or freeze cancels the dash, including during its wind-up.'],
 cog:['Adaptive','Consecutive direct hits from the same guardian deal 35% less damage. Alternate guardians; hero hits and periodic burns are not reduced.'],
 anchor:['Shielded','Its anchor blocks knockback while the shield remains. Prism Scribe breaks the shield quickly; Rift Hammer can break and push it in one hit; Gale Fan or Sora can push it after the shield is gone.'],
 leech:['Disruptor','Reduces hero skill recovery by 40% within 1.6 tiles. Multiple Leeches do not stack; move the hero away or freeze the Leech. Normal hero attacks and movement cooldown are unaffected.'],
 moth:['Veiled','Takes 30% less normal damage outside 2.4 tiles of the hero. Move the hero near its path to disperse the veil. Periodic burn and Ren’s Stormfall bypass it.'],
 cinder:['Shielded','Its heatproof shell blocks periodic burn damage while shielded. Direct attacks still break the shield; use Prism Scribe then Ember Witch on the exposed core.'],
 scarab:['Regenerator','Its shield recharges after 2.5 seconds without damage. Keep pressure with rapid guardians or Ember Witch; Prism Scribe breaks shields faster. Obsidian Needle blocks regeneration for 3 seconds.'],
 binder:['Disruptor','Increases nearby guardians’ attack intervals by 25% within 1.45 tiles. Burning or freezing shuts down its aura; multiple Binders do not stack.'],
 courier:['Support','On defeat, nearby non-boss allies sprint 25% faster for 2.4 seconds within 1.5 tiles. Slow or freeze Mist Courier before its defeat to prevent the pulse.'],
 prismoracle:['Boss','Survival from wave 163. At 65% and 30% health, charges Threefold Rite for 3.6 seconds. Hit with one damage, one control and one support guardian during each charge to interrupt. Repeated hits of the same role do not count twice; hero hits do not count. If it finishes, gains a 280-point shield.'],
 sphinx:['Boss','Survival from wave 151. At 55% health it charges Opal Riddle for five seconds. Strike with a hero skill while a Moon Etcher mark is active to interrupt. Otherwise two Opal Mantas spawn.'],
 reefking:['Boss','Survival from wave 139. At 65% and 30% health charges Pearl Chorus for four seconds. Hit him directly with two different guardians protected by active Pearl Sentinels. Failure adds a shield equal to 16% of maximum health.'],
 leviathan:['Boss','Survival from wave 118. At 65% and 30% health charges Tidal Grasp for four seconds. Keep the hero outside 2.6 tiles for 0.8 consecutive seconds to interrupt. Failure locks hero movement for 3.5 seconds, but normal attacks and skills still work.'],
 briarqueen:['Boss','Survival from wave 107. At 65% and 30% health, summons a linked Briar Herald and charges for 4.5 seconds. Freeze or silence that Herald to interrupt; merely killing it without control does not interrupt. Failure gives the Queen a shield of up to 18% maximum health.'],
 lunar:['Boss','Survival from wave 84. At 65% and 30% life, charges a 3.2-second shroud. Interrupt with hero within 2.4 tiles and an active Moon Beacon within 1.8 tiles. Otherwise the boss evades normal guardian selection for 2.2 seconds; hero, burns and area hits still work.'],
 solar:['Boss','Survival from wave 77. At 65% and 30% health, charges a solar surge for 3.6 seconds. Interrupt with burning and slow or freeze together. Otherwise ordinary escorts within 2.4 tiles gain 45% haste for 4 seconds. Tide Keeper clears haste; it does not stack with Courier haste.'],
 glassharbinger:['Boss','Survival from wave 66. At 65% and 30% health, links up to three nearby shielded ordinary escorts for 3.2 seconds. Break their shields to interrupt the ritual; otherwise half of their remaining shields transfer to the boss, capped at 15% of maximum HP. Set Prism Scribe or Rift Hammer to Linked: intercept linked shields, then automatically focus the boss.'],
 rimedragon:['Boss','Survival from wave 53. At 65% and 30% health, charges Rime Breath for 3 seconds. Ignite it to interrupt; otherwise nearby ordinary escorts gain 25% damage reduction for 4 seconds while not burning.'],
 monarch:['Boss','At 65% and 30% health, charges a crystal ward for 3.4 seconds with a shield equal to 12% of maximum HP. Break the shield to prevent two Lattice Sentinels from joining the wave. Use Prism Scribe or Rift Hammer.'],
 archivist:['Boss','At 65% and 30% health, charges a seal for 3.2 seconds. Two normal hero attacks during the charge interrupt it. If it succeeds, hero skill recovery stops for four seconds; normal attacks and movement still work.'],
 chronarch:['Boss','At 65% and 30% health, charges a time lock for 2.8 seconds. Hit with three different guardians to interrupt it; otherwise guardians within 2.4 tiles stop attacking for 2.2 seconds.'],
 matriarch:['Boss','At 65% and 30% health, charges a constellation for 2.6 seconds. Move the hero within 2.4 tiles to interrupt it; otherwise two Astral Moths appear behind the boss.'],
 regent:['Boss','At 65% and 30% health, charges a two-second veil. Nearby non-boss escorts gain shields equal to 20% of max HP (no stacking). Slow or freeze the Regent to stop each veil.'],
 sovereign:['Boss','At 68% and 32% health, begins a 2.6-second healing ritual. Deal 8% of maximum HP during the ritual to prevent a 12% heal. Save hero skills and burst attacks.'],
 tempest:['Boss','Charges at 65% and 30% health, then dashes at triple speed. Slow or freeze to stop each rush.'],
 boss:['Boss','Save a hero skill to interrupt Eclipse Ward and keep Boss priority pressure.']
};
const CODEX_FILTERS=[['all','All'],['monsters','Monsters'],['bosses','Bosses'],['summons','Summons']];
function enemyMatches(id,query){
 const e=TD.ENEMIES[id],tip=CODEX_TIPS[id]||['Enemy','Scout the next wave for actual battle values.'];
 const words=guardianSearchText(query).split(/\s+/).filter(Boolean);
 const hay=guardianSearchText(e.name+' '+tip.join(' '));
 return words.every(word=>hay.includes(word));
}
function enemySearchCount(count,total){return count+' of '+total+' foes · Base stats; actual health and shields scale by realm, wave and difficulty.';}
function filterEnemySearch(g,value){
 if(!g||g.type!=='tower'||g.td||!g.tdCodexOpen)return false;
 g.tdEnemyQuery=String(value||'').slice(0,80);
 const cards=root.document?.querySelectorAll('[data-codex-enemy]')||[];let count=0;
 for(const card of cards){card.hidden=!enemyMatches(card.dataset.codexEnemy,g.tdEnemyQuery);if(!card.hidden)count++;}
 const note=root.document?.querySelector('#td-enemy-search-count');if(note)note.textContent=enemySearchCount(count,Object.keys(TD.ENEMIES).length);
 const empty=root.document?.querySelector('#td-enemy-search-empty');if(empty)empty.hidden=count!==0;
 return true;
}
function enemyCounterCards(id){
 const picks=scoutRecommendations({groups:[{type:id}]},false);
 if(!picks.length)return '';
 return '<details class="td-enemy-counters"><summary>Recommended guardians ('+picks.length+')</summary><div>'+picks.map(({type,why})=>'<article data-counter-guardian="'+type+'">'+heroPortrait(type,TD.TOWERS[type])+'<div><strong>'+E(TD.TOWERS[type].name)+' · '+TD.TOWERS[type].cost+' gold</strong><small>'+E(why)+'</small></div></article>').join('')+'</div></details>';
}
function enemyCodex(g){
 const open=!!g.tdCodexOpen,filter=CODEX_FILTERS.some(([id])=>id===g.tdCodexFilter)?g.tdCodexFilter:'all';
 const types=Object.keys(TD.ENEMIES);
 const included=type=>filter==='all'||(filter==='bosses'?TD.isBoss(type):filter==='summons'?CODEX_TIPS[type]?.[0]==='Summoned':!TD.isBoss(type)&&CODEX_TIPS[type]?.[0]!=='Summoned');
 const visible=types.filter(included),query=g.tdEnemyQuery||'',matched=visible.filter(id=>enemyMatches(id,query)).length;
 return '<section class="td-codex" aria-labelledby="td-codex-title"><div class="td-codex-heading"><div><h3 id="td-codex-title">Enemy codex</h3><small>'+types.length+' foes · Know their strengths and counters</small></div>'+
  '<button class="td-mini" data-td-action="codex" aria-controls="td-codex-panel" aria-expanded="'+open+'">'+(open?'Close codex':'Open codex')+'</button></div>'+
  '<div id="td-codex-panel"'+(open?'':' hidden')+'>'+(open?
   '<div class="td-guardian-search"><label for="td-enemy-query">Search foes</label><div><input id="td-enemy-query" data-td-enemy-search type="search" maxlength="80" placeholder="Name, ability or counter" value="'+E(query)+'"><button class="td-mini" data-td-action="clearEnemyQuery">Clear</button></div></div>'+
   '<div class="td-codex-filters" role="group" aria-label="Enemy category">'+CODEX_FILTERS.map(([id,label])=>
    '<button class="td-mini" data-td-action="codexFilter" data-td-codex="'+id+'" aria-pressed="'+(id===filter)+'">'+label+'</button>').join('')+'</div>'+
   '<p class="td-codex-note" id="td-enemy-search-count" role="status">'+enemySearchCount(matched,types.length)+'</p><p id="td-enemy-search-empty" class="td-codex-note"'+(matched?' hidden':'')+'>No foes match. Try a name, ability or counter.</p>'+
   '<ul class="td-codex-list">'+visible.map(id=>{
    const enemy=TD.ENEMIES[id],row=SPRITE_ROWS.indexOf(id),tip=CODEX_TIPS[id]||['Enemy','Scout the next wave for actual battle values.'];
    const stats=[enemy.hp+' HP',enemy.shield?enemy.shield+' shield':null,enemy.armor?Math.round(enemy.armor*100)+'% armor':null,id==='ram'?'2–4 shrine damage':enemy.leak+' shrine damage'].filter(Boolean);
    return '<li data-codex-enemy="'+id+'"'+(enemyMatches(id,query)?'':' hidden')+'><div class="td-codex-icon" aria-hidden="true" style="--enemy-color:'+enemy.color+';--enemy-row:'+(-Math.max(0,row)*64)+'px;--enemy-atlas-height:'+SPRITE_ROWS.length*64+'px"><b>'+enemy.symbol+'</b></div>'+
     '<div><strong>'+E(enemy.name)+'</strong><small class="td-codex-role">'+tip[0]+'</small><div class="td-codex-stats">'+stats.map(x=>'<span>'+x+'</span>').join('')+'</div>'+
     '<p>'+E(tip[1])+'</p>'+enemyCounterCards(id)+'</div></li>';
   }).join('')+'</ul>':'')+'</div></section>';
}
const GUARDIAN_CODEX_SORTS={
 roster:['Roster',null],
 price:['Lowest cost',(a,b)=>a.cost-b.cost],
 range:['Longest range',(a,b)=>b.range-a.range],
 rhythm:['Fastest attack',(a,b)=>a.interval-b.interval]
};
const guardianSearchText=value=>String(value||'').normalize('NFD').replace(/[\u0300-\u036f]/g,'').toLowerCase().trim();
function guardianMatches(id,t,query){
 const words=guardianSearchText(query).split(/\s+/).filter(Boolean);
 const hay=guardianSearchText(t.name+' '+t.desc+' '+ROLE_LABELS[GUARDIAN_ROLES[id]]);
 return words.every(word=>hay.includes(word));
}
function guardianSearchCount(count,total){return count+' of '+total+' guardians · Base level-one stats, before talents, upgrades and terrain bonuses.';}
function filterGuardianSearch(g,value){
 if(!g||g.type!=='tower'||g.td||!g.tdGuardianCodexOpen)return false;
 g.tdGuardianQuery=String(value||'').slice(0,80);
 const list=root.document?.querySelectorAll('[data-codex-guardian]')||[];
 let count=0;for(const card of list){const id=card.dataset.codexGuardian,t=TD.TOWERS[id];card.hidden=!t||!guardianMatches(id,t,g.tdGuardianQuery);if(!card.hidden)count++;}
 const note=root.document?.querySelector('#td-guardian-search-count');if(note)note.textContent=guardianSearchCount(count,Object.keys(TD.TOWERS).length);
 const empty=root.document?.querySelector('#td-guardian-search-empty');if(empty)empty.hidden=count!==0;
 return true;
}
function guardianCodex(g){
 const open=!!g.tdGuardianCodexOpen,filter=Object.hasOwn(ROLE_LABELS,g.tdGuardianCodexFilter)?g.tdGuardianCodexFilter:'all';
 const entries=Object.entries(TD.TOWERS),visible=entries.filter(([id])=>filter==='all'||GUARDIAN_ROLES[id]===filter);
 const sort=Object.hasOwn(GUARDIAN_CODEX_SORTS,g.tdGuardianCodexSort)?g.tdGuardianCodexSort:'roster';
 const compare=GUARDIAN_CODEX_SORTS[sort][1];
 const query=g.tdGuardianQuery||'',matched=visible.filter(([id,t])=>guardianMatches(id,t,query)).length;
 if(compare)visible.sort((a,b)=>compare(a[1],b[1])||a[1].name.localeCompare(b[1].name));
 return '<section class="td-codex td-guardian-codex" aria-labelledby="td-guardian-codex-title"><div class="td-codex-heading"><div><h3 id="td-guardian-codex-title"><span id="td-jump-guides" tabindex="-1">Guardian codex</span></h3><small>'+entries.length+' guardians · Compare before battle</small></div>'+
  '<button class="td-mini" data-td-action="guardianCodex" aria-controls="td-guardian-codex-panel" aria-expanded="'+open+'">'+(open?'Close guardian codex':'Open guardian codex')+'</button></div>'+
  '<div id="td-guardian-codex-panel"'+(open?'':' hidden')+'>'+(open?
  '<div class="td-guardian-search"><label for="td-guardian-query">Search guardians</label><div><input id="td-guardian-query" data-td-guardian-search type="search" maxlength="80" placeholder="Name or ability" value="'+E(query)+'"><button class="td-mini" data-td-action="clearGuardianQuery">Clear</button></div></div>'+
  '<div class="td-codex-filters" role="group" aria-label="Guardian codex roles">'+Object.entries(ROLE_LABELS).map(([id,label])=>'<button class="td-mini" data-td-guardian-codex="'+id+'" aria-pressed="'+(id===filter)+'">'+label+'</button>').join('')+'</div>'+
  '<div class="td-codex-filters" role="group" aria-label="Guardian codex order">'+Object.entries(GUARDIAN_CODEX_SORTS).map(([id,[label]])=>'<button class="td-mini" data-td-codex-sort="'+id+'" aria-pressed="'+(id===sort)+'">'+label+'</button>').join('')+'</div>'+
  '<p class="td-codex-note" id="td-guardian-search-count" role="status">'+guardianSearchCount(matched,entries.length)+'</p><p class="td-codex-note" id="td-guardian-search-empty"'+(matched?' hidden':'')+'>No guardians match. Try a different name, ability or role.</p>'+
  '<ul class="td-codex-list">'+visible.map(([id,t])=>'<li data-codex-guardian="'+id+'"'+(guardianMatches(id,t,query)?'':' hidden')+' style="--unit:'+t.color+'">'+heroPortrait(id,t)+'<div><strong>'+E(t.name)+'</strong><small class="td-codex-role">'+ROLE_LABELS[GUARDIAN_ROLES[id]]+'</small><div class="td-codex-stats"><span>'+t.cost+' gold</span><span>'+t.damage+' DMG</span><span>'+t.range.toFixed(2)+' tiles</span><span>'+t.interval.toFixed(2)+'s</span></div><p>'+E(t.desc)+'</p></div></li>').join('')+'</ul>':'')+'</div></section>';
}
function mirrorTrialCard(){
 const best=trainingBest('mirrors','normal',true);
 return '<section class="td-mirror-trial" aria-labelledby="td-mirror-title"><div><small class="td-mirror-kicker">NEW BOSS CHALLENGE</small>'+
  '<h3 id="td-mirror-title">Mirror Court</h3><p>Try the Mirror Empress, the new enemies and both new guardians. Two towers are ready to use.</p>'+
  '<small>3 waves · Akira fixed kit · no campaign rewards'+(best?' · Best: '+trainingLabel(best):'')+'</small></div>'+
  '<svg viewBox="0 0 76 76" aria-hidden="true" focusable="false"><circle cx="38" cy="38" r="34" fill="#20344d" stroke="#70cfdc" stroke-width="1.5"/><path d="M9 21 26 28 38 8 50 28 67 21 60 49 38 68 16 49Z" fill="#43597e" stroke="#aaf5ff" stroke-width="2.5"/><path d="M38 23 51 39 38 55 25 39Z" fill="#b6f5ff"/><path d="M14 39 20 46 14 54 8 46ZM62 39 68 46 62 54 56 46Z" fill="#8bd5e9"/></svg>'+
  '<button class="btn wide" data-td-action="mirrorTrial">Play boss challenge</button></section>';
}
function tempestTrialCard(){
 const best=trainingBest('tempestTrial','normal',true);
 return '<section class="td-mirror-trial td-tempest-trial" aria-labelledby="td-tempest-title"><div><small class="td-mirror-kicker">NEW · STORM CHALLENGE</small>'+
  '<h3 id="td-tempest-title">Storm Throne</h3><p>Ground the Tempest King with Yuki and Frost Mage. Gale Fan controls the Ash Hounds.</p>'+
  '<small>3 waves · Fixed kit · no campaign rewards'+(best?' · Best: '+trainingLabel(best):'')+'</small></div>'+
  '<span class="td-tempest-seal" aria-hidden="true">♜</span><button class="btn wide" data-td-action="tempestTrial">Play storm challenge</button></section>';
}
function sovereignTrialCard(){
 const best=trainingBest('sovereignTrial','normal',true);
 return '<section class="td-mirror-trial td-sovereign-trial" aria-labelledby="td-sovereign-title"><div><small class="td-mirror-kicker">NEW · JADE CHALLENGE</small>'+
  '<h3 id="td-sovereign-title">Sovereign Court</h3><p>Break the Jade Sovereign’s healing ritual with Ren. Sun Herald and Prism Scribe are already deployed.</p>'+
  '<small>3 waves · Fixed kit · no campaign rewards'+(best?' · Best: '+trainingLabel(best):'')+'</small></div>'+
  '<span class="td-tempest-seal" aria-hidden="true">♔</span><button class="btn wide" data-td-action="sovereignTrial">Play jade challenge</button></section>';
}
function mistTrialCard(){
 const best=trainingBest('mistTrial','normal',true);
 return '<section class="td-mirror-trial td-mist-trial" aria-labelledby="td-mist-title"><div><small class="td-mirror-kicker">NEW · MIST CHALLENGE</small>'+
  '<h3 id="td-mist-title">Mist Court</h3><p>Disperse the Mist Regent’s shielding veils with Yuki, Tide Keeper and Frost Mage.</p>'+
  '<small>3 waves · Fixed kit · no campaign rewards'+(best?' · Best: '+trainingLabel(best):'')+'</small></div>'+
  '<span class="td-tempest-seal" aria-hidden="true">♖</span><button class="btn wide" data-td-action="mistTrial">Play mist challenge</button></section>';
}
function oracleTrialCard(){const best=trainingBest('oracleTrial','normal',true);return '<section class="td-mirror-trial td-sphinx-trial" aria-labelledby="td-oracle-title"><div><small class="td-mirror-kicker">NEW · THREEFOLD CHALLENGE</small><h3 id="td-oracle-title">Oracle Court</h3><p>During each Rite, strike with all three guardian roles.</p><small>3 waves · Ren fixed kit · no campaign rewards'+(best?' · Best: '+trainingLabel(best):'')+'</small></div><span class="td-tempest-seal" aria-hidden="true">✺</span><button class="btn wide" data-td-action="oracleTrial">Play oracle challenge</button></section>';}
function sphinxTrialCard(){const best=trainingBest('sphinxTrial','normal',true);return '<section class="td-mirror-trial td-sphinx-trial" aria-labelledby="td-sphinx-title"><div><small class="td-mirror-kicker">NEW · OPAL CHALLENGE</small><h3 id="td-sphinx-title">Opal Court</h3><p>Hit a marked Sphinx with Aiko’s skill during Opal Riddle.</p><small>3 waves · Aiko fixed kit · no campaign rewards'+(best?' · Best: '+trainingLabel(best):'')+'</small></div><span class="td-tempest-seal" aria-hidden="true">♜</span><button class="btn wide" data-td-action="sphinxTrial">Play opal challenge</button></section>';}
function reefTrialCard(){const best=trainingBest('reefTrial','normal',true);return '<section class="td-mirror-trial td-reef-trial" aria-labelledby="td-reef-title"><div><small class="td-mirror-kicker">NEW · PEARL CHALLENGE</small><h3 id="td-reef-title">Pearl Court</h3><p>Two Pearl-protected guardians must strike the Reef King during his chorus.</p><small>3 waves · Mira fixed kit · no campaign rewards'+(best?' · Best: '+trainingLabel(best):'')+'</small></div><span class="td-tempest-seal" aria-hidden="true">♚</span><button class="btn wide" data-td-action="reefTrial">Play pearl challenge</button></section>';}
function abyssTrialCard(){const best=trainingBest('abyssTrial','normal',true);return '<section class="td-mirror-trial td-abyss-trial" aria-labelledby="td-abyss-title"><div><small class="td-mirror-kicker">NEW · ABYSSAL CHALLENGE</small><h3 id="td-abyss-title">Abyssal Court</h3><p>Retreat Sora during Tidal Grasp. Three guardians are ready.</p><small>3 waves · Sora fixed kit · no campaign rewards'+(best?' · Best: '+trainingLabel(best):'')+'</small></div><span class="td-tempest-seal" aria-hidden="true">≈</span><button class="btn wide" data-td-action="abyssTrial">Play abyssal challenge</button></section>';}
function briarTrialCard(){const best=trainingBest('briarTrial','normal',true);return '<section class="td-mirror-trial td-briar-trial" aria-labelledby="td-briar-title"><div><small class="td-mirror-kicker">NEW · BRIAR CHALLENGE</small><h3 id="td-briar-title">Briar Crown Court</h3><p>Freeze or silence the linked Herald. Three guardians are ready.</p><small>3 waves · Yuki fixed kit · no campaign rewards'+(best?' · Best: '+trainingLabel(best):'')+'</small></div><span class="td-tempest-seal" aria-hidden="true">♛</span><button class="btn wide" data-td-action="briarTrial">Play briar challenge</button></section>';}
function lunarTrialCard(){
 const best=trainingBest('lunarTrial','normal',true);
 return '<section class="td-mirror-trial td-lunar-trial" aria-labelledby="td-lunar-title"><div><small class="td-mirror-kicker">LUNAR CHALLENGE</small>'+
  '<h3 id="td-lunar-title">Lunarglass Court</h3><p>Interrupt the Gatekeeper with Ren and Moon Beacon close together. Three guardians are ready.</p>'+
  '<small>3 waves · Ren fixed kit · no campaign rewards'+(best?' · Best: '+trainingLabel(best):'')+'</small></div>'+
  '<span class="td-tempest-seal" aria-hidden="true">☽</span><button class="btn wide" data-td-action="lunarTrial">Play lunar challenge</button></section>';
}
function solarTrialCard(){
 const best=trainingBest('solarTrial','normal',true);
 return '<section class="td-mirror-trial td-solar-trial" aria-labelledby="td-solar-title"><div><small class="td-mirror-kicker">NEW · SOLAR CHALLENGE</small>'+
  '<h3 id="td-solar-title">Solar Court</h3><p>Combine fire and frost to interrupt the Colossus. Three guardians are ready.</p>'+
  '<small>3 waves · Yuki fixed kit · no campaign rewards'+(best?' · Best: '+trainingLabel(best):'')+'</small></div>'+
  '<span class="td-tempest-seal" aria-hidden="true">☀</span><button class="btn wide" data-td-action="solarTrial">Play solar challenge</button></section>';
}
function prismforgeTrialCard(){
 const best=trainingBest('prismforgeTrial','normal',true);
 return '<section class="td-mirror-trial td-prismforge-trial" aria-labelledby="td-prismforge-title"><div><small class="td-mirror-kicker">NEW · PRISMFORGE CHALLENGE</small>'+
  '<h3 id="td-prismforge-title">Prismforge Court</h3><p>Break the Harbinger’s linked shields. Prism Scribe, Obsidian Needle and Rift Hammer are ready.</p>'+
  '<small>3 waves · Ren fixed kit · no campaign rewards'+(best?' · Best: '+trainingLabel(best):'')+'</small></div>'+
  '<span class="td-tempest-seal" aria-hidden="true">◇</span><button class="btn wide" data-td-action="prismforgeTrial">Play prismforge challenge</button></section>';
}
function emberglassTrialCard(){
 const best=trainingBest('emberglassTrial','normal',true);
 return '<section class="td-mirror-trial td-emberglass-trial" aria-labelledby="td-emberglass-title"><div><small class="td-mirror-kicker">NEW · EMBERGLASS CHALLENGE</small>'+
  '<h3 id="td-emberglass-title">Emberglass Court</h3><p>Ignite the Rime Dragon to interrupt its breath. Ember Witch, Cinder Duelist and Phoenix Brazier are ready.</p>'+
  '<small>3 waves · Akira fixed kit · no campaign rewards'+(best?' · Best: '+trainingLabel(best):'')+'</small></div>'+
  '<span class="td-tempest-seal" aria-hidden="true">◈</span><button class="btn wide" data-td-action="emberglassTrial">Play emberglass challenge</button></section>';
}
function frostspireTrialCard(){
 const best=trainingBest('frostspireTrial','normal',true);
 return '<section class="td-mirror-trial td-frostspire-trial" aria-labelledby="td-frostspire-title"><div><small class="td-mirror-kicker">NEW · FROSTSPIRE CHALLENGE</small>'+
  '<h3 id="td-frostspire-title">Frostspire Court</h3><p>Shatter the Monarch’s crystal ward. Rift Hammer, Prism Scribe and Glacier Ronin are ready.</p>'+
  '<small>3 waves · Yuki fixed kit · no campaign rewards'+(best?' · Best: '+trainingLabel(best):'')+'</small></div>'+
  '<span class="td-tempest-seal" aria-hidden="true">❖</span><button class="btn wide" data-td-action="frostspireTrial">Play frostspire challenge</button></section>';
}
function archiveTrialCard(){
 const best=trainingBest('archiveTrial','normal',true);
 return '<section class="td-mirror-trial td-archive-trial" aria-labelledby="td-archive-title"><div><small class="td-mirror-kicker">NEW · ARCHIVE CHALLENGE</small>'+
  '<h3 id="td-archive-title">Archive Court</h3><p>Break the Archivist’s seals with Ren’s normal attacks. Runic Quill, Frost Mage and Spirit Archer are ready.</p>'+
  '<small>3 waves · Fixed kit · no campaign rewards'+(best?' · Best: '+trainingLabel(best):'')+'</small></div>'+
  '<span class="td-tempest-seal" aria-hidden="true">▤</span><button class="btn wide" data-td-action="archiveTrial">Play archive challenge</button></section>';
}
function clockworkTrialCard(){
 const best=trainingBest('clockworkTrial','normal',true);
 return '<section class="td-mirror-trial td-clockwork-trial" aria-labelledby="td-clockwork-title"><div><small class="td-mirror-kicker">NEW · CLOCKWORK CHALLENGE</small>'+
  '<h3 id="td-clockwork-title">Clockwork Court</h3><p>Interrupt the Chronarch with three different guardians. Harmony Harp, Frost Mage and Rift Hammer are ready.</p>'+
  '<small>3 waves · Sora fixed kit · no campaign rewards'+(best?' · Best: '+trainingLabel(best):'')+'</small></div>'+
  '<span class="td-tempest-seal" aria-hidden="true">⌛</span><button class="btn wide" data-td-action="clockworkTrial">Play clockwork challenge</button></section>';
}
function astralTrialCard(){
 const best=trainingBest('astralTrial','normal',true);
 return '<section class="td-mirror-trial td-astral-trial" aria-labelledby="td-astral-title"><div><small class="td-mirror-kicker">NEW · ASTRAL CHALLENGE</small>'+
  '<h3 id="td-astral-title">Astral Court</h3><p>Move Yuki near the Matriarch to break her constellations. Tide Keeper and Spirit Archer are already deployed.</p>'+
  '<small>3 waves · Fixed kit · no campaign rewards'+(best?' · Best: '+trainingLabel(best):'')+'</small></div>'+
  '<span class="td-tempest-seal" aria-hidden="true">♝</span><button class="btn wide" data-td-action="astralTrial">Play astral challenge</button></section>';
}
const MAP_FILTERS=Object.freeze({all:'All',ready:'Ready',cleared:'Cleared',locked:'Locked'});
const BOSS_FILTERS=Object.freeze({all:'Any boss',...Object.fromEntries(Object.keys(TD.ENEMIES).filter(id=>TD.isBoss(id)&&TD.MAPS.some((_,i)=>TD.campaignBosses(i).some(b=>b.type===id))).map(id=>[id,TD.ENEMIES[id].name]))});
function bossCardSummary(map){
 const names=[...new Set(TD.campaignBosses(map).map(({type})=>TD.ENEMIES[type].name))];
 return names.length?'<small class="td-map-boss">♜ '+names.map(E).join(' · ')+'</small>':'';
}
function nextRealm(p,diff){
 return TD.MAPS.findIndex((_,i)=>unlocked(p,i)&&!p.records[i+':'+diff]);
}
function difficultyPicker(diff){
 return '<div class="td-difficulty" role="group" aria-label="Campaign difficulty">'+DIFFS.map(id=>'<button class="td-mini '+(diff===id?'active':'')+'" data-td-difficulty="'+id+'" aria-pressed="'+(diff===id)+'">'+TD.DIFFICULTIES[id].name+'</button>').join('')+'</div>';
}
function nextRealmCard(p,diff){
 const i=nextRealm(p,diff),clearedCount=TD.MAPS.filter((_,j)=>!!p.records[j+':'+diff]).length;
 if(i<0)return '<section class="td-next-realm" aria-label="Next campaign mission"><div><small>CAMPAIGN · '+TD.DIFFICULTIES[diff].name+'</small><h3>All available missions cleared</h3><p>'+clearedCount+'/'+TD.MAPS.length+' cleared on this difficulty.</p></div>'+difficultyPicker(diff)+'<button class="td-mini" data-td-jump="campaign">Review realm list</button></section>';
 const m=TD.MAPS[i];
 return '<section class="td-next-realm" aria-label="Next campaign mission"><div>'+realmSeal(i)+'<small>CAMPAIGN · '+TD.DIFFICULTIES[diff].name+' · CHAPTER '+(i+1)+'</small><h3>'+E(m.name)+'</h3><p>'+m.waves+' waves · '+clearedCount+'/'+TD.MAPS.length+' cleared</p>'+bossCardSummary(i)+'</div>'+difficultyPicker(diff)+'<button class="btn wide" data-td-action="nextRealm">Start next mission</button></section>';
}
function realmMatches(i,query){
 const m=TD.MAPS[i];if(!m)return false;const hay=guardianSearchText(m.name+' '+m.subtitle+' chapter '+(i+1)+' '+TD.campaignBosses(i).map(x=>TD.ENEMIES[x.type].name).join(' '));
 return guardianSearchText(query).split(/\s+/).filter(Boolean).every(word=>hay.includes(word));
}
function filterRealmSearch(g,value){
 if(!g||g.td)return;g.tdRealmQuery=String(value||'').slice(0,80);
 const cards=root.document?.querySelectorAll?.('.td-map-browser [data-td-map]')||[];let count=0;
 for(const card of cards){card.hidden=!realmMatches(Number(card.dataset.tdMap),g.tdRealmQuery);if(!card.hidden)count++;}
 const status=root.document?.getElementById('td-realm-search-count');if(status)status.textContent=count+' of '+TD.MAPS.length+' realms';
 const empty=root.document?.getElementById('td-realm-search-empty');if(empty)empty.hidden=count>0||cards.length===0;
}
function campaignCards(p,diff,g){
 const filter=Object.hasOwn(MAP_FILTERS,g.tdMapFilter)?g.tdMapFilter:'all';
 const blueprints=readBlueprints();
 const rows=TD.MAPS.map((m,i)=>({m,i,r:p.records[i+':'+diff],lock:!unlocked(p,i)}));
 const included=({r,lock})=>filter==='all'||(filter==='ready'&&!lock&&!r)||(filter==='cleared'&&!!r)||(filter==='locked'&&lock);
 const bossFilter=Object.hasOwn(BOSS_FILTERS,g.tdBossFilter)?g.tdBossFilter:'all';
 const visible=rows.filter(row=>included(row)&&(bossFilter==='all'||TD.campaignBosses(row.i).some(x=>x.type===bossFilter))),query=g.tdRealmQuery||'',matched=visible.filter(row=>realmMatches(row.i,query));
 return '<section class="td-map-browser" aria-label="Campaign realm list"><div class="td-map-progress"><strong>'+rows.filter(row=>!!row.r).length+'/'+rows.length+' cleared</strong><small>'+TD.DIFFICULTIES[diff].name+' · '+rows.filter(row=>!row.lock).length+' unlocked</small></div>'+
 '<div class="td-map-filters" role="group" aria-label="Filter campaign realms">'+Object.entries(MAP_FILTERS).map(([id,label])=>
 '<button class="td-mini" data-td-map-filter="'+id+'" aria-pressed="'+(filter===id)+'">'+label+'</button>').join('')+'</div>'+
 '<button class="td-mini td-boss-filter-toggle" data-td-action="bossFilterToggle" aria-expanded="'+!!g.tdBossFilterOpen+'" aria-controls="td-boss-filter-panel">Boss filter · '+E(BOSS_FILTERS[bossFilter])+'</button>'+
 '<div id="td-boss-filter-panel" class="td-boss-filter-panel" role="group" aria-label="Filter realms by boss"'+(g.tdBossFilterOpen?'':' hidden')+'>'+Object.entries(BOSS_FILTERS).map(([id,label])=>'<button class="td-mini" data-td-boss-filter="'+id+'" aria-pressed="'+(bossFilter===id)+'">'+E(label)+'</button>').join('')+'</div>'+
 '<div class="td-guardian-search"><label for="td-realm-query">Search realms</label><div><input id="td-realm-query" data-td-realm-search type="search" maxlength="80" placeholder="Realm, terrain, boss or chapter" value="'+E(query)+'"><button class="td-mini" data-td-action="clearRealmQuery">Clear</button></div></div>'+
 '<small class="td-map-count" id="td-realm-search-count" role="status">'+matched.length+' of '+rows.length+' realms</small><p class="td-realm-search-empty" id="td-realm-search-empty"'+(matched.length||!visible.length?' hidden':'')+'>No realms match the search.</p>'+blueprintLibrary(g,blueprints)+
 (visible.length?visible.map(({m,i,r,lock})=>'<button class="td-level td-map-'+i+'" data-td-map="'+i+'" '+(lock?'disabled':'')+(realmMatches(i,query)?'':' hidden')+'><div class="td-map-art">'+realmSeal(i)+'</div><div><small class="td-act">CHAPTER '+(i+1)+'</small><strong>'+m.name+'</strong><small>'+m.subtitle+' · '+m.waves+' waves</small>'+bossCardSummary(i)+(blueprints[i]?'<small class="td-map-plan">Blueprint · '+blueprints[i].units.length+' guardians</small>':'')+'<small class="td-stars">'+(r?'★'.repeat(r.stars)+'☆'.repeat(3-r.stars):'☆☆☆')+'</small><small>'+(lock?'Clear '+TD.MAPS[i-1].name+' to unlock':r?'Best: '+r.lives+'/'+r.maxLives+' lives':'Not cleared')+'</small></div><b>'+(lock?'🔒':'›')+'</b></button>').join(''):'<p class="td-map-empty">No realms in this category on '+TD.DIFFICULTIES[diff].name+'.</p>')+'</section>';
}
function heroLoadoutPreview(p,id){
 const spec=TD.HEROES[id],v=profile(p,id),rank=rankOf(v);
 const power=TD.heroCombatStats({type:id,level:1,rank,gear:v.gear,loot:lootBonus(p,id),skills:heroSkills(p,id)});
 return '<section class="td-loadout-preview" aria-label="Selected hero combat preview"><div><strong>'+E(spec.name)+' · Rank '+rank+'</strong><small>Battle level 1 · equipped bonuses included</small></div>'+
 '<div class="td-loadout-stats"><span><small>Basic hit</small><b id="td-loadout-basic">'+power.attackDamage.toFixed(1)+'</b></span><span><small>Skill hit</small><b id="td-loadout-skill">'+power.skillDamage.toFixed(1)+'</b></span><span><small>Skill cooldown</small><b id="td-loadout-cooldown">'+power.skillCooldown.toFixed(1)+'s</b></span><span><small>Range / interval</small><b>'+spec.range.toFixed(2)+' · '+spec.interval.toFixed(2)+'s</b></span></div>'+
 '<small>Before battle bonuses, terrain and enemy defenses.</small></section>';
}
function heroCompare(p,g,selected){
 const open=!!g.tdHeroCompare,base=g.tdHeroCompareMode==='base';
 return '<section class="td-hero-compare" aria-label="Hero comparison"><button class="td-mini td-hero-compare-toggle" data-td-action="heroCompare" aria-expanded="'+open+'">'+(open?'Hide hero comparison':'Compare all heroes')+'</button>'+(open?
 '<div class="td-hero-compare-controls" role="group" aria-label="Hero comparison bonuses"><button class="td-mini" data-td-hero-compare-mode="equipped" aria-pressed="'+!base+'">Equipped</button><button class="td-mini" data-td-hero-compare-mode="base" aria-pressed="'+base+'">Base kit</button></div><small>Battle level 1 · '+(base?'No permanent upgrades':'Rank, gear and skills included')+' · Before enemy defenses</small><div class="td-hero-compare-grid">'+HERO_LIST.map(id=>{
  const spec=TD.HEROES[id],v=profile(p,id),power=TD.heroCombatStats(base?{type:id,level:1}:{type:id,level:1,rank:rankOf(v),gear:v.gear,loot:lootBonus(p,id),skills:heroSkills(p,id)});
  return '<article class="td-hero-compare-card'+(selected===id?' active':'')+'" data-td-hero-comparison="'+id+'">'+heroPortrait(id,spec)+'<div><strong>'+E(spec.name)+(selected===id?' · Selected':'')+'</strong><small>'+E(spec.skill)+'</small><div class="td-hero-compare-stats"><span>Basic <b>'+power.attackDamage.toFixed(1)+'</b></span><span>Skill <b>'+power.skillDamage.toFixed(1)+'</b></span><span>Cooldown <b>'+power.skillCooldown.toFixed(1)+'s</b></span><span>Range <b>'+spec.range.toFixed(2)+'</b></span></div></div></article>';
 }).join('')+'</div>':'')+'</section>';
}
function directCampaign(g){
 const p=progress(),hero=g.tdHero||'akira';
 return '<section class="td-direct-guide" aria-labelledby="td-direct-campaign-title"><h2 id="td-direct-campaign-title" tabindex="-1">Campaign browser</h2><small>Choose a realm and hero. Starting another battle requires confirmation if you have a save.</small><button class="btn secondary wide" data-td-action="closeDirectCampaign">Back to campaign hub</button>'+newBattleReview(g,savedBattle())+difficultyPicker(g.tdDifficulty||'normal')+'<div class="td-direct-heroes" role="group" aria-label="Campaign hero">'+HERO_LIST.map(id=>'<button class="td-mini" data-td-hero="'+id+'" aria-pressed="'+(hero===id)+'">'+heroPortrait(id,TD.HEROES[id])+E(TD.HEROES[id].name)+'</button>').join('')+'</div>'+campaignCards(p,g.tdDifficulty||'normal',g)+'</section>';
}
function choose(g){if(g.tdDirectCampaign)return directCampaign(g);if(g.tdDirectHero)return '<section class="td-direct-guide" aria-labelledby="td-direct-hero-title"><h2 id="td-direct-hero-title" tabindex="-1">Hero comparison</h2><p class="td-codex-note">Compare the base kits and your equipped bonuses. This does not choose a hero or change a save.</p><button class="btn secondary wide" data-td-action="closeDirectHero">Back to campaign</button>'+heroCompare(progress(),g,g.tdHero||'akira')+'</section>';if(g.tdDirectTraining)return '<section class="td-direct-guide" aria-label="Training browser"><button class="btn secondary wide" data-td-action="closeDirectTraining">Back to campaign</button>'+difficultyPicker(g.tdDifficulty||'normal')+practicePanel(g)+'</section>';if(g.tdDirectBrief)return '<section class="td-direct-guide" aria-labelledby="td-direct-brief-title"><h2 id="td-direct-brief-title" tabindex="-1">Realm reconnaissance</h2><p class="td-codex-note">Preview any campaign route and its encounters. This does not start a battle or unlock a realm.</p><button class="btn secondary wide" data-td-action="closeDirectBrief">Back to campaign</button>'+difficultyPicker(g.tdDifficulty||'normal')+terrainBrief(g,progress(),g.tdDifficulty||'normal')+'</section>';if(g.tdDirectGuide)return '<section class="td-direct-guide" aria-label="Guardian comparison"><button class="btn secondary wide" data-td-action="closeDirectGuide">Back to campaign</button>'+guardianCodex(g)+'</section>';const p=progress(),diff=g.tdDifficulty||'normal',hero=g.tdHero||'akira';
 const point=savedBattle(),saved=point?.state;return '<section class="td-campaign"><div class="td-ascension-hero"><div class="td-campaign-art"><span>✦</span></div><div class="td-campaign-copy"><small>SHADOW SIEGE</small><h2 id="ss-hub-title" tabindex="-1">ECLIPSE</h2><p>'+TD.MAPS.length+' realms. One last shrine. Choose your legend.</p><small class="td-campaign-chapter">Latest realm · '+E(TD.MAPS.at(-1).name)+'</small></div><div class="td-medal"><b>★ '+medals(p)+'</b><small>Campaign medals</small></div></div><div class="td-campaign-tabs">'+action('battleTab','Campaign',!g.tdTalentTab?'active':'')+action('talentTab','Talents',g.tdTalentTab?'active':'')+'</div>'+(!g.tdTalentTab?modeShortcuts(diff,saved)+newBattleReview(g,point)+resumeCard(point)+nextRealmCard(p,diff):'')+soundSettings()+effectsSettings()+exportPanel(p,g)+(g.tdTalentTab?
 '<div class="td-training"><h3>Guardian training</h3><p class="muted">Spend medals earned from your best campaign clears. Permanent local upgrades.</p><b class="gold">'+balance(p)+' medals available</b>'+Object.entries(TD.TALENTS).map(([id,t])=>{const rank=p.talents[id]||0;return '<div class="td-training-row"><div><h3>'+t.name+'</h3><small>'+t.desc+'</small><div class="td-stars">'+('★'.repeat(rank)+'☆'.repeat(3-rank))+'</div></div><button class="btn secondary" data-td-train="'+id+'" '+(rank>=3||balance(p)<talentCost(rank)?'disabled':'')+'>'+(rank>=3?'MAX':talentCost(rank)+' ★')+'</button></div>';}).join('')+'</div>':
 oracleTrialCard()+sphinxTrialCard()+reefTrialCard()+abyssTrialCard()+briarTrialCard()+lunarTrialCard()+solarTrialCard()+prismforgeTrialCard()+emberglassTrialCard()+frostspireTrialCard()+mirrorTrialCard()+tempestTrialCard()+archiveTrialCard()+clockworkTrialCard()+astralTrialCard()+mistTrialCard()+sovereignTrialCard()+enemyCodex(g)+guardianCodex(g)+'<div class="td-loadout"><h3 id="td-jump-hero" tabindex="-1">Choose your hero</h3><div class="td-hero-select">'+HERO_LIST.map(id=>{const h=TD.HEROES[id];return '<button class="td-hero-card '+(hero===id?'active':'')+'" data-td-hero="'+id+'" aria-pressed="'+(hero===id)+'" style="--unit:'+h.color+'">'+heroPortrait(id,h)+'<strong>'+h.name+'</strong><small>'+h.title+'</small></button>';}).join('')+'</div><small class="td-hero-desc">'+TD.HEROES[hero].skill+' — '+TD.HEROES[hero].desc+'</small>'+heroLoadoutPreview(p,hero)+heroCompare(p,g,hero)+'</div>'+equipmentPanel(p,hero,g)+skillPanel(p,hero)+inventory(p,hero,g)+questPanel(p)+'<button class="btn secondary wide" id="td-jump-endless" data-td-action="survival">Endless War · Best wave '+(p.survival?.[diff]||0)+'</button>'+practicePanel(g)+dailyPanel()+'<h3 id="td-jump-campaign" tabindex="-1">Campaign missions</h3><button class="td-mini td-brief-toggle" data-td-action="terrainBrief" aria-expanded="'+!!g.tdBriefOpen+'">'+(g.tdBriefOpen?'Hide terrain briefing':'Scout campaign terrain')+'</button>'+terrainBrief(g,p,diff)+campaignCards(p,diff,g))+'<p class="legal">Victory earns 25 cosmetic arcade coins within the daily limit. Medals and battle gold have no cash value.</p></section>';
}
function settle(g){if(!g?.td||g.finished||!['won','lost'].includes(g.td.phase))return false;g.finished=true;if(g.td.mode==='practice'){g.score=0;g.tdRankReward=null;g.tdNewTrainingBest=Number.isInteger(g.td.dailyDay)?saveDailyBest(g.td):saveTrainingBest(g.td);return true;}g.tdRankReward=awardHero(g.td);g.score=g.td.phase==='won'?3:0;if(g.td.mode==='survival'){const p=progress();p.survival=p.survival||{};p.survival[g.td.difficulty]=Math.max(p.survival[g.td.difficulty]||0,g.td.wave-1);saveProgress(p);}else if(g.td.phase==='won')record(g.td);clearCheckpoint();return true;}
const ASCENSION_INFO={
 focus:{name:'Focus',mark:'◆',tip:'Damage and armor penetration'},
 spread:{name:'Spread',mark:'✦',tip:'Range and attack speed'},
};
function ascensionPreview(s,t,id){
 const info=ASCENSION_INFO[id],stats=TD.stats({...t,spec:id},s);
 return '<button class="btn secondary td-branch td-branch-'+id+'" data-td-spec="'+id+'"><strong><span aria-hidden="true">'+info.mark+'</span> '+info.name+'</strong><small>'+info.tip+'</small><span class="td-branch-stats"><span>'+stats.damage+' DMG</span><span>'+stats.range.toFixed(2)+' RNG</span><span>'+stats.interval.toFixed(2)+' SEC</span></span></button>';
}
function battleCell(s,i,targeting,unit,coverage,movePreview){
 const isPath=s.pathSet.has(i),pathTerrain=TD.pathTerrainAt(s,i),terrain=pathTerrain||TD.buildTerrainAt(s,i);
 const coord=(i%TD.COLS+1)+', '+(Math.floor(i/TD.COLS)+1);
 const recovery=movePreview?Math.round(TD.heroRecoveryAt(s,i)*100):100;
 const attack=movePreview?Math.round(TD.heroAttackFactorAt(s,i)*100):100;
 const relays=movePreview&&TD.MAPS[s.map].buildTerrain?.kind==='relay'?TD.heroRelayCountAt(s,i):0;
 const tally=coverage?.get(i),branch=unit&&ASCENSION_INFO[unit.spec],name=unit?TD.TOWERS[unit.type].name+', level '+unit.level+(branch?', '+branch.name+' ascension':''):(isPath?'Enemy path':'Build tile');
 return '<button class="td-cell '+(isPath?'td-path':'')+'" data-td-cell="'+i+'" aria-label="'+name+' at '+coord+(terrain?' · '+terrain.name+' · '+terrain.label:'')+(tally===undefined?'':' · '+tally+' guardians in range')+(recovery!==100?' · '+recovery+'% hero skill recovery':'')+(relays?' · '+relays+' powered relay'+(relays===1?'':'s'):'')+(attack!==100?' · '+attack+'% basic hero attack':'')+'" '+(isPath&&!targeting?'disabled':'')+'>'+(terrain?'<span class="td-terrain-marker'+(pathTerrain?' td-path-marker':'')+'" aria-hidden="true" style="--terrain:'+terrain.color+'">'+terrain.symbol+'</span>':'')+(branch?'<span class="td-cell-branch td-branch-'+unit.spec+'" aria-hidden="true">'+branch.mark+'</span>':'')+(recovery!==100?'<span class="td-hero-recovery-tile" aria-hidden="true">'+recovery+'%</span>':'')+(relays?'<span class="td-hero-relay-tile" aria-hidden="true">⚙'+relays+'</span>':'')+(attack!==100?'<span class="td-hero-script-tile" aria-hidden="true">⚔'+attack+'%</span>':'')+(tally===undefined?'':'<span class="td-coverage-dot '+(tally===0?'uncovered':tally>1?'overlap':'covered')+'" aria-hidden="true">'+tally+'</span>')+'</button>';
}
const TARGET_COPY={
 first:['First','Closest to your shrine.'],
 strong:['Strong','Most health and shield remaining.'],
 near:['Near','Closest to this guardian.'],
 weak:['Weak','Least health and shield remaining.'],
 healer:['Healers','Attack healers in range first, otherwise target the enemy closest to the shrine.'],
 support:['Support foes','Prioritize ordinary enemies that heal, protect, cleanse, accelerate or disrupt; otherwise First.'],
 crown:['Crown link','Prioritize the Briar Queen’s linked Herald during a crown, then other ordinary support foes, then First.'],
 twilight:['Dual status','Attack foes both burning and slowed or frozen first; otherwise First.'],
 etched:['Etched','Attack enemies with an active Moon Etcher mark first to use Opal Spear’s +50% damage; otherwise First.'],
 linked:['Linked','Prioritize active Harbinger-linked shields in range, then bosses, then First.'],
 repairable:['Repairable','Prefer unmarked ordinary foes with shield capacity, even after their shield breaks; then marked foes, then First.'],
 burning:['Burning','Attack burning foes in range first to use Cinder Duelist’s bonus; otherwise attack the foe closest to the shrine.'],
 chilled:['Chilled','Attack slowed or frozen foes in range first to use Glacier Ronin’s bonus; otherwise attack the foe closest to the shrine.'],
 nullscribe:['Scribes','Attack Null Scribes in range first, otherwise target the enemy closest to the shrine.'],
 binder:['Binders','Attack Dusk Binders in range first, otherwise target the enemy closest to the shrine.'],
 warden:['Wardens','Attack Lantern Wardens in range first, otherwise target the enemy closest to the shrine.'],
 boss:['Boss','Attack the boss in range first, otherwise target the enemy closest to the shrine.'],
 shielded:['Shields','Attack enemies with active shields in range first, otherwise target the enemy closest to the shrine.'],
};
function targetPanel(t,s){
 const hasWardens=TD.wardensInMode(s.map,s.mode,s.scenario)||t.target==='warden';
 const hasBinders=TD.bindersInMode(s.map,s.mode,s.scenario)||t.target==='binder';
 const hasScribes=TD.nullScribesInMode(s.map,s.mode,s.scenario)||t.target==='nullscribe';
 const hasShields=['prism','rift'].includes(t.type)||t.target==='shielded';
 const selected=TD.TARGET_MODES.includes(t.target)?t.target:'first';
 return '<div class="td-target'+(hasWardens||hasBinders||hasShields||hasScribes||t.type==='glacier'||t.type==='cinderblade'||t.type==='obsidian'||t.type==='twilight'||t.type==='opalspear'||['hunter','exorcist'].includes(t.type)?' td-target-wide':'')+'" role="group" aria-label="Target priority"><small>Target</small>'+TD.TARGET_MODES.filter(k=>(k!=='warden'||hasWardens)&&(k!=='binder'||hasBinders)&&(k!=='shielded'||hasShields)&&(k!=='nullscribe'||hasScribes)&&(k!=='chilled'||t.type==='glacier')&&(k!=='burning'||t.type==='cinderblade')&&(k!=='repairable'||t.type==='obsidian')&&(k!=='linked'||['prism','rift'].includes(t.type))&&(k!=='twilight'||t.type==='twilight')&&(k!=='crown'||['hunter','exorcist'].includes(t.type))&&(k!=='etched'||t.type==='opalspear')).map(k=>'<button class="td-mini '+(selected===k?'active':'')+'" aria-pressed="'+(selected===k)+'" data-td-target="'+k+'"'+(selected===k?' aria-describedby="td-target-explanation"':'')+'>'+TARGET_COPY[k][0]+'</button>').join('')+'<small class="td-target-help" id="td-target-explanation">'+TARGET_COPY[selected][1]+'</small></div>';
}
function nextUpgrade(s,t){
 if(t.level>=TD.maxLevel(t))return null;
 const a=TD.stats(t,s),b=TD.stats({...t,level:t.level+1},s);
 return {damage:a.damage+' → '+b.damage,range:a.range.toFixed(2)+' → '+b.range.toFixed(2),interval:a.interval.toFixed(2)+' → '+b.interval.toFixed(2)+'s',cost:TD.upgradeCost(t)};
}
function upgradePreview(s,t){
 const u=nextUpgrade(s,t);if(!u)return '';
 return '<section class="td-upgrade-preview" aria-label="Next guardian level"><div><strong>Next level · '+(t.level+1)+'</strong><small id="td-upgrade-afford">'+(s.gold>=u.cost?'Ready · '+u.cost+' gold':u.cost-s.gold+' more gold needed')+'</small></div>'+
 '<div class="td-upgrade-comparisons"><span><small>Damage</small><b id="td-upgrade-damage">'+u.damage+'</b></span><span><small>Range</small><b id="td-upgrade-range">'+u.range+'</b></span><span><small>Interval</small><b id="td-upgrade-interval">'+u.interval+'</b></span></div></section>';
}
function targetPreviewText(s,t){
 const v=TD.guardianTargetPreview(s,t);
 return v?.type?'If fired now: '+TD.ENEMIES[v.type].name+' · '+v.count+' in range':'No enemies in range';
}
function targetConditionsText(s,t){
 const v=TD.guardianTargetPreview(s,t,true);
 return v?.type?[v.hp+' HP',...(v.shield?[v.shield+' shield']:[]),...v.conditions].join(' · '):'';
}
function upgradePanel(s,t){if(!t)return '';const a=TD.stats(t,s),max=TD.maxLevel(t),spec=t.spec,terrain=TD.buildTerrainAt(s,t.cell);
 return '<div class="td-upgrade card" id="td-selected-guardian" tabindex="-1"><div class="td-unit-detail">'+heroPortrait(t.type,TD.TOWERS[t.type])+'<div><h3>'+TD.TOWERS[t.type].name+' · Lv. '+t.level+'</h3><small class="td-guardian-role">Role · '+ROLE_LABELS[GUARDIAN_ROLES[t.type]]+'</small><small><span id="td-selected-damage">'+a.damage+' DMG</span> · <span id="td-selected-range">'+a.range.toFixed(1)+' RNG</span> · <span id="td-selected-interval">'+a.interval.toFixed(2)+' SEC</span></small>'+(['nova','bell','tide','phoenix'].includes(t.type)?'<small class="td-terrain-note">Area radius · '+a.splash.toFixed(2)+' tiles</small>':'')+'<small id="td-aiko-status" class="td-terrain-note"'+(t.aikoRange>0?'':' hidden')+'>✧ Beacon Weave · range +20% · '+Math.max(0,t.aikoRange||0).toFixed(1)+'s</small><small id="td-pearl-status" class="td-terrain-note"'+(TD.pearlSource(s,t)?'':' hidden')+'>◉ Pearl Sentinel · range protection</small><small id="td-siren-status" class="td-terrain-note"'+(TD.sirenSource(s,t)?'':' hidden')+'>♫ Coral Siren · attack range −25%</small><small id="td-bind-status" class="td-terrain-note"'+(TD.binderSource(s,t)?'':' hidden')+'>☍ Dusk Binder · attack interval +25%</small><small id="td-warder-status" class="td-terrain-note"'+(TD.warderSource(s,t)?'':' hidden')+'>✿ Briar Warder · Binding protection</small>'+(terrain?'<small class="td-terrain-note">'+terrain.symbol+' '+terrain.name+' · '+terrain.label+'</small>':'')+'<small id="td-time-lock" class="td-terrain-note"'+(t.timeLock>0?'':' hidden')+'>⌛ Time-locked · attacks paused</small>'+(terrain?.heroDamage?'<small id="td-relay-status" class="td-terrain-note">'+(TD.relayActive(s,t.cell)?'Gear Relay · Hero in range':'Gear Relay · Hero outside range')+'</small>':'')+(TD.auraSource(s,t)?'<small class="td-terrain-note">☀ Sun Herald · 15% shorter attack interval</small>':'')+(t.type==='sun'?'<small class="td-terrain-note">☀ Nearby guardians supported: '+s.towers.filter(u=>u.type!=='sun'&&Math.hypot(TD.xy(u.cell).x-TD.xy(t.cell).x,TD.xy(u.cell).y-TD.xy(t.cell).y)<=TD.TOWERS.sun.auraRadius).length+' · No stacking</small>':'')+(t.type==='weaver'?'<small class="td-terrain-note">✧ Hero recovery aura · 2 tiles · Nonstacking</small>':'')+(t.type==='moon'?'<small id="td-moon-charge" class="td-terrain-note">Moon Lance · '+(t.focusHits||0)+'/3 consecutive hits</small>':'')+'</div></div>' +targetPanel(t,s)+(s.phase==='wave'?'<p class="td-live-target" id="td-live-target">'+targetPreviewText(s,t)+'</p><p class="td-live-conditions" id="td-live-conditions"'+(targetConditionsText(s,t)?'':' hidden')+'>'+targetConditionsText(s,t)+'</p>':'')+upgradePreview(s,t)+(t.level===3&&!spec?
 '<div class="td-ascend"><small>Compare paths to unlock levels 4 and 5.</small><div>'+ascensionPreview(s,t,'focus')+ascensionPreview(s,t,'spread')+'</div></div>':
 '<button class="btn secondary wide" data-td-action="upgrade" '+(t.level>=max?'disabled':'')+'>'+(t.level>=max?'Max level':'Upgrade · '+TD.upgradeCost(t)+' gold')+'</button>')+(ASCENSION_INFO[spec]?'<small class="td-branch-current td-branch-'+spec+'"><span aria-hidden="true">'+ASCENSION_INFO[spec].mark+'</span> '+ASCENSION_INFO[spec].name+' ascension</small>':'')+'<button class="btn outline wide" data-td-action="sell">Sell · '+Math.floor(t.spent*.6)+' gold</button></div>';
}
const QUICK_TRIAL_ACTIONS=Object.freeze({mirrors:'mirrorTrial',tempestTrial:'tempestTrial',sovereignTrial:'sovereignTrial',mistTrial:'mistTrial',astralTrial:'astralTrial',clockworkTrial:'clockworkTrial',archiveTrial:'archiveTrial',frostspireTrial:'frostspireTrial',emberglassTrial:'emberglassTrial',prismforgeTrial:'prismforgeTrial',solarTrial:'solarTrial',lunarTrial:'lunarTrial',briarTrial:'briarTrial',abyssTrial:'abyssTrial',reefTrial:'reefTrial',sphinxTrial:'sphinxTrial',oracleTrial:'oracleTrial'});
function replayAction(s){
 if(s.mode==='practice'){
  if(Number.isInteger(s.dailyDay))return 'data-td-action="dailyPractice" data-td-day="'+s.dailyDay+'"';
  if(s.quickTrial&&Object.hasOwn(QUICK_TRIAL_ACTIONS,s.scenario))return 'data-td-action="'+QUICK_TRIAL_ACTIONS[s.scenario]+'"';
  return 'data-td-action="practice"';
 }
 return s.mode==='survival'?'data-td-action="survival"':'data-td-map="'+s.map+'"';
}
function result(g){const s=g.td,w=s.phase==='won',hero=s.hero,practice=s.mode==='practice';return '<section class="td-result card"><div class="td-trophy">'+(w?'✦':'◈')+'</div><h2>'+(w?'REALM DEFENDED':'SHRINE FALLEN')+'</h2><div class="td-result-stars">'+(w?'★'.repeat(TD.stars(s))+'☆'.repeat(3-TD.stars(s)):'☆☆☆')+'</div><p>'+TD.MAPS[s.map].name+' · '+TD.DIFFICULTIES[s.difficulty].name+' · Wave '+s.wave+'/'+(s.mode==='survival'?'∞':s.totalWaves)+'</p><div class="td-results"><span><b>'+s.kills+'</b>Enemies defeated</span><span><b>'+s.lives+'/'+s.maxLives+'</b>Lives left</span><span><b>'+s.towers.length+'</b>Guardians</span><span><b>'+(hero?hero.level:'—')+'</b>Battle level</span></div>'+(practice?practiceRecap(s):waveSummary(s))+rankReward(g)+(practice&&g.tdStarter&&s.scenario==='mixed'&&w?'<section class="td-starter-guide" aria-label="Beginner training complete"><strong>First defense complete</strong><p>Ready for the campaign? Choose Campaign below, then start Sakura Gate. Your practice did not change your campaign.</p></section>':'')+(practice?trainingResult(s,g):w?(g.awarded?'<h3 class="gold">+25 arcade coins claimed</h3>':root.tdCanClaim()?'<button class="btn wide" data-action="finish">Claim 25 arcade coins</button>':'<p>Daily arcade coin limit reached.</p>'):'<p>No arcade coins for a defeat. Try a different formation.</p>')+'<button class="btn secondary wide" '+replayAction(s)+'>Play again</button><button class="btn outline wide" data-td-action="campaign">Campaign</button><button class="btn outline wide" data-nav="games">Back to arcade</button></section>';}
function practiceRecap(s){
 if(!s.practiceReports?.length)return '';
 const rows=s.practiceReports.map(r=>'<li><strong>Wave '+r.wave+' · '+(r.cleared?'Cleared':'Shrine fell')+'</strong>'+
  '<div><span>'+r.kills+' defeated</span><span>'+r.livesLost+' lives lost</span><span>+'+(r.bounty+r.bonus)+' combat gold</span><span>'+r.seconds+'s battle time</span></div></li>');
 return '<section class="td-wave-report td-practice-recap" aria-label="Training battle report"><h3>Battle report</h3>'+
  '<ol>'+rows.join('')+'</ol><small>Combat gold includes wave bonuses, not guardian sales.</small></section>';
}
function waveSummary(s){
 const r=s.waveReport;if(!r||s.phase==='wave')return '';
 return '<section class="td-wave-report" aria-label="Last wave report"><h3>Wave '+r.wave+' report</h3><div>'+
  '<span><b>'+r.kills+'</b> Defeated</span><span><b>'+r.livesLost+'</b> Lives lost</span>'+
  '<span><b>+'+(r.bounty+r.bonus)+'</b> Combat gold</span><span><b>'+r.seconds+'s</b> Battle time</span>'+
  '</div><small>'+r.bounty+' bounty'+(r.bonus?' · '+r.bonus+' clear bonus':'')+' · Excludes guardian sales</small></section>';
}
function scoutRecommendations(report,includeFallback=true){
 const has=type=>report.groups.some(group=>group.type===type),picks=[];
 const add=(type,why)=>{if(!picks.some(p=>p.type===type))picks.push({type,why});};
 if(has('archivist')||has('ink'))add('quill','Strengthen the next normal hero attack');
 if(has('chronarch')){add('harp','Combine different guardian hits');add('spirit','Long-range boss pressure');add('frost','Keep the boss in range');}
 if(has('rime')){add('flame','Burning melts the Rime Shell cold armor');add('cinderblade','Extra damage to burning foes');}
 if(has('lattice')){add('gale','Separate the protected formation with knockback');add('glacier','Extra damage after the target is frozen or slowed');}
 if(has('binder'))add('warder','Protect nearby guardians from Binding');
 if(has('prismoracle')){add('spirit','Damage role hit for Threefold Rite');add('frost','Control role hit for Threefold Rite');add('etcher','Support role hit for Threefold Rite');add('prism','Break the shield if the Rite finishes');}
 if(has('sphinx')){add('etcher','Mark the Sphinx before casting a hero skill during Opal Riddle');add('weaver','Recover hero skill faster');add('oath','Extra direct damage during the charge');}
 if(has('reefking')){add('pearl','Protect two attacking guardians for the Pearl Chorus interruption');add('spirit','Long-range direct attacks during the charge');add('prism','Break shields if the chorus completes');add('oath','Extra boss damage during Pearl Chorus');}
 if(has('leviathan')){add('spirit','Long-range pressure while the hero retreats');add('frost','Slow the boss and cover the retreat');add('weaver','Support skill recovery away from the boss');}
 if(has('briarqueen')){add('exorcist','Use Crown link targeting to silence the linked Herald');add('hunter','Crown link targets the Herald first');add('prism','Break any crown shield');}
 if(has('devourer')){add('exorcist','Silence Lantern Devourer before its range-dispel pulse');add('hunter','Bonus damage against support foes');add('frost','Slow the Devourer and support freezing');}
 if(has('opal')){add('etcher','Break Opal Ward and mark for the next hero skill');add('spirit','Full normal guardian damage avoids the one-time skill ward');add('moon','Sustained normal attacks against Opal Mantas');}
 if(has('siren')){add('pearl','Protect other guardians from the range penalty');add('exorcist','Silence the range disruption aura');add('spirit','Long-range pressure from outside the song');add('hunter','Bonus damage against support foes');}
 if(has('undertow')){add('tidelantern','Protect hero movement recovery within the Lantern aura');add('exorcist','Silence the movement recovery aura');add('hunter','Bonus damage against support foes');}
 if(has('thorncharger')){add('netter','Stop the first shell sprint and punish active dashes');add('frost','Slow before the shell breaks');}
 if(has('briar')){add('exorcist','Silence the Herald before its defeat');add('prism','Break newly granted shields');}
 if(has('purifier')){add('exorcist','Silence the cleansing pulse');add('hunter','Bonus direct damage against support foes');}
 if(has('stalker')){add('beacon','Passively reveal Phase Stalkers');add('nova','Area hits can strike a veiled Stalker');add('phoenix','Burn and area damage bypass the target veil');}
 if(has('ram')){add('prism','Break Bastion Ram shields before the shrine');add('rift','Break the ram shield and push it away');add('gate','75% extra damage in the final stretch');}
 if(has('lunar')){add('beacon','Combine reveal aura and nearby hero');add('nova','Area hits can strike through shroud');}
 if(has('solar')){add('flame','Ignite the Colossus');add('frost','Slow it while burning');add('twilight','Dual status priority amplifies combined fire and frost');}
 if(has('glassharbinger')){add('prism','Linked priority targets the actual linked escorts');add('rift','Break and push shield-bearing escorts');}
 if(has('rimedragon')){add('flame','Ignite the Dragon to interrupt Rime Breath');add('phoenix','Burn frost-armored escorts');}
 if(has('monarch')){add('rift','Break the Monarch’s crystal shield');add('prism','Extra damage to the crystal shield');}
 if(has('anchor'))add('rift','Break the anchor shield and push');
 if(has('cog')){add('harp','Boost hits from alternating guardians');add('spirit','Add a different long-range attacker');}
 if(has('warden')||has('cinder')||has('shield')||has('scarab'))add('prism','Break shields or protective links');
 if(has('glassmender')){add('obsidian','Repairable priority marks escorts even with zero shield');add('exorcist','Silence shield repair');add('prism','Break repaired shields');}
 if(has('scarab'))add('obsidian','Stop Jade Scarab shield regeneration');
 if(has('nullscribe')||has('leech')||has('binder'))add('exorcist','Silence enemy support abilities');
 if(has('nullscribe'))add('frost','Slow escorts and support hero freezing');
 if(has('hourglass')||has('hound')||has('tempest')||has('regent')||has('courier')||has('swift'))add('frost','Slow the fast or charging foes');
 if(has('ink')||has('husk')||has('binder')||has('moth')||has('scarab'))add('flame','Burn through enemy special effects');
 if(has('armor')||has('titan')||has('sovereign')||has('healer')||has('boss'))add('spirit','Piercing, long-range direct damage');
 if(has('empress')||has('reflection'))add('nova','Area attacks clear grouped reflections');
 if(includeFallback){add('blade','Low-cost damage at a bend');add('nova','Area damage where enemies group');}
 return picks.slice(0,3);
}
function scoutTools(report){
 return '<section class="td-scout-tools" aria-label="Suggested guardians"><h4>Suggested guardians</h4><small>Plan a placement without spending gold.</small><div>'+scoutRecommendations(report).map(({type,why})=>'<button class="td-mini" data-td-scout-type="'+type+'"><strong>'+E(TD.TOWERS[type].name)+'</strong><small>'+E(why)+' · '+TD.TOWERS[type].cost+' gold</small><span aria-hidden="true">Plan ›</span></button>').join('')+'</div></section>';
}
function scoutHeroAdvice(report,s){
 if(!s.hero)return '';
 const has=type=>report.groups.some(group=>group.type===type),tips=[];
 if(has('siren'))tips.push('Freeze or silence Coral Sirens, or keep guardians outside 1.6 tiles of their song.');
 if(has('undertow'))tips.push('Keep the hero away from Undertow Eels to recover movement normally; freeze or silence when crossing their aura.');
 if(has('archivist'))tips.push('The Archivist needs two normal hero hits during its seal. Keep the hero close.');
 if(has('ink'))tips.push('Ink Shade loses its veil after two normal hero hits.');
 if(has('matriarch'))tips.push('Move within 2.4 tiles of the Astral Matriarch during its constellation.');
 if(has('leech'))tips.push('Keep the hero outside Rune Leech’s drain radius or freeze it.');
 if(has('lunar'))tips.push('Move your hero within 2.4 tiles while Moon Beacon covers the Gatekeeper.');
 if(has('glassmender')&&s.hero.type==='yuki')tips.push('Frozen Realm pauses the Glass Mender’s repair pulse.');
 if(has('rimedragon')&&s.hero.type==='akira')tips.push('Save Dragon Slash to ignite Rime Dragon during its breath charge.');
 if(has('nullscribe')&&s.hero.type==='yuki')tips.push('Frozen Realm pauses Null Scribe’s cleansing pulse.');
 if(!tips.length)return '';
 const terrain=TD.MAPS[s.map].pathTerrain?.kind==='script'?'Scriptorium Sigils strengthen normal hero attacks.':TD.MAPS[s.map].buildTerrain?.kind==='relay'?'Gear Relay guardians can gain damage when the hero moves nearby.':'';
 return '<section class="td-scout-hero" aria-label="Hero tactical advice"><h4>Hero tactics · '+E(TD.HEROES[s.hero.type].name)+'</h4><p>'+E(tips.slice(0,2).join(' '))+(terrain?' '+E(terrain):'')+'</p><button class="td-mini" data-td-action="scoutHeroMove">Preview hero position</button></section>';
}
function waveInfo(s,g){
 const report=TD.waveIntel(s);if(!report)return '';
 const mod=TD.modifier(report.wave,s.totalWaves),has=type=>report.groups.some(group=>group.type===type);
 const wardTip=has('warden')?'Lantern Wardens cut normal damage to nearby allies by '+Math.round(TD.WARD_REDUCTION*100)+'%. Use Wardens priority with a Prism Scribe, or freeze the Warden to break its links. ':'';
 const huskTip=has('husk')?'A Mirror Husk breaks into two fast splinters unless it is burning when defeated. Use Ember Witch or Akira’s fire. ':'';
 const mirrorTip=has('empress')?'At 60% health, the Mirror Empress summons two Crown Reflections. They reduce normal damage to her by '+Math.round(TD.MIRROR_REDUCTION*100)+'% until both are gone. Use First priority or area attacks to clear them. ':'';
 const tip=has('boss')?'Save a hero skill to interrupt the Void Lord’s Eclipse Ward. Use Boss priority to keep pressure on it.':has('healer')?'Set a guardian to Healers to stop shamans restoring the pack.':has('shield')||has('armor')||has('titan')?'Use armor penetration against armored targets; account for the separate shield shown below.':has('swift')?'Slow the fast Wisps near a bend to give your guardians more time to fire.':'Look for bends that let guardians cover the path twice.';
 const houndTip=has('hound')?'Ash Hounds sprint 50% faster at half health unless slowed or frozen. Counter with Frost Mage, Lotus Bell or Yuki. Gale Fan can push them back. ':'';
 const tempestTip=has('tempest')?'Tempest King charges at 65% and 30% health, then dashes. Slow or freeze him to cancel each rush. ':'';
 const sovereignTip=has('sovereign')?'Jade Sovereign charges a healing ritual at 68% and 32% health. Deal 8% of maximum HP in 2.6 seconds to interrupt. ':'';
 const regentTip=has('regent')?'Mist Regent charges two escort-shielding veils. Slow or freeze it to interrupt. ':'';
 const courierTip=has('courier')?'Mist Courier speeds up nearby allies on defeat. Slow or freeze it to prevent its pulse. ':'';
 const binderTip=has('binder')?'Dusk Binders increase nearby guardian attack intervals by 25%. Burn or freeze to disable their aura. ':'';
 const lunarTip=has('lunar')?'Lunar Gatekeeper charges a shroud. Bring hero within 2.4 tiles and Moon Beacon within 1.8 to break it. ':'';
 const solarTip=has('solar')?'Solar Colossus charges a 3.6-second surge. Burn and slow or freeze together to interrupt; Twilight Archer on Dual status priority amplifies damage. Tide Keeper clears escort haste. ':'';
 const glassBossTip=has('glassharbinger')?'Glass Harbinger links nearby shield-bearing escorts. Break all linked shields before the ritual finishes. Use Linked priority on Prism Scribe or Rift Hammer to intercept the linked shields and automatically return to Boss. ':'';
 const dragonTip=has('rimedragon')?'Rime Dragon charges Rime Breath. Ignite the Dragon before 3 seconds; otherwise its nearby escorts gain temporary frost armor. ':'';
 const monarchTip=has('monarch')?'Frostspire Monarch charges a crystal ward. Break its shield before 3.4 seconds to prevent two Lattice Sentinels. ':'';
 const archiveTip=has('archivist')?'The Archivist charges a seal. Two normal hero attacks interrupt it; otherwise skill recovery stops for four seconds. ':'';
 const chronoTip=has('chronarch')?'The Chronarch charges a time lock. Hit with three different guardians to interrupt it. ':'';
 const matriarchTip=has('matriarch')?'Astral Matriarch summons moths unless your hero approaches within 2.4 tiles during a constellation. ':'';
 const rimeTip=has('rime')?'Rime Shell gains 35% damage reduction while slowed or frozen. Burning removes its cold armor. ':'';
 const latticeTip=has('lattice')?'Lattice Sentinel gains 25% normal damage reduction near ordinary escorts. Knockback or Yuki’s freeze exposes it. ':'';
 const oracleTip=has('prismoracle')?'Threefold Rite: damage, control and support guardians must all hit the Prism Oracle during its charge. ':'';
 const sphinxTip=has('sphinx')?'Opal Riddle: hit with a hero skill while Moon Etcher mark is active during the five-second charge. ':'';
 const reefTip=has('reefking')?'Pearl Chorus: two different Pearl-protected guardians must hit during the four-second charge. ':'';
 const abyssTip=has('leviathan')?'Tidal Grasp: move the hero outside 2.6 tiles for 0.8 consecutive seconds before the four-second charge ends. ':'';
 const briarQueenTip=has('briarqueen')?'Briar Queen charges a crown at 65% and 30% health. Freeze or silence the linked Herald within 4.5 seconds to prevent a new shield. ':'';
 const opalTip=has('opal')?'Opal Manta reduces its first hero skill hit by 60%; direct guardian fire deals normal damage. ':'';
 const sirenTip=has('siren')?'Coral Siren reduces guardian attack range by 25% within 1.6 tiles; freeze or silence to stop the song. ':'';
 const undertowTip=has('undertow')?'Undertow Eel slows hero movement recovery to 65% inside 1.5 tiles; freeze, silence or leave its aura. ':'';
 const thornTip=has('thorncharger')?'Thorn Charger sprints when its first shield breaks; slow or freeze to prevent or stop the burst. ':'';
 const briarTip=has('briar')?'Briar Herald grants 40-point shields to up to three nearby unshielded escorts on defeat. Freeze or silence it before defeating it. ':'';
 const purifierTip=has('purifier')?'Dawn Purifier removes allied burn and slow. Freeze it or use Seal Monk; freeze and damage marks are not cleansed. ':'';
 const stalkerTip=has('stalker')?'Phase Stalker veils once at 55% health for 1.4 seconds. Hero attacks, burns and area attacks still hit it; Moon Beacon reveals it within 1.8 tiles. ':'';
 const ramTip=has('ram')?'Bastion Ram deals 4 shrine damage while shielded, 2 once its shield breaks. Prioritize Shields before it reaches the shrine. ':'';
 const glassTip=has('glassmender')?'Glass Mender repairs nearby ordinary shields. Freeze or silence it, then break the shields. Obsidian Needle on Repairable priority marks shield-bearing escorts even when their shields are depleted. ':'';
 const devourerTip=has('devourer')?'Lantern Devourer consumes Beacon Weave range bonuses. Freeze or silence the pulse. ':'';
 const nullTip=has('nullscribe')?'Null Scribe cleanses allied damage marks. Set guardians to Scribes priority, use Seal Monk or freeze it with Yuki’s skill to stop the pulse. ':'';
 const inkTip=has('ink')?'Ink Shade reduces direct guardian damage by 40%. Two normal hero attacks disperse its veil. ':'';
 const hourTip=has('hourglass')?'Hourglass Sprites wind up every four seconds. Slow or freeze them to cancel the dash. ':'';
 const cogTip=has('cog')?'Cog Revenant adapts to repeated hits from the same guardian. Alternate attackers. ':'';
 const anchorTip=has('anchor')?'Anchor Sentinel cannot be pushed while shielded. Break the shield first. ':'';
 const leechTip=has('leech')?'Rune Leech drains hero skill recovery nearby. Reposition the hero or freeze it. ':'';
 const mothTip=has('moth')?'Astral Moth has a damage veil when far from the hero. Move within 2.4 tiles or use burning. ':'';
 const cinderTip=has('cinder')?'Cinder Carapace blocks burn damage until its shield breaks. Use Prism Scribe first. ':'';
 const scarabTip=has('scarab')?'Jade Scarabs recharge shields after 2.5 seconds without damage. Keep constant pressure with fast guardians or burning. ':'';
 const details=g.tdWaveIntel?'<div class="td-wave-intel" id="td-wave-intel"><p>'+wardTip+huskTip+mirrorTip+houndTip+tempestTip+sovereignTip+binderTip+courierTip+regentTip+lunarTip+solarTip+glassBossTip+dragonTip+monarchTip+archiveTip+chronoTip+matriarchTip+rimeTip+latticeTip+oracleTip+sphinxTip+reefTip+abyssTip+briarQueenTip+opalTip+sirenTip+undertowTip+thornTip+briarTip+purifierTip+stalkerTip+ramTip+glassTip+devourerTip+nullTip+inkTip+hourTip+cogTip+anchorTip+leechTip+mothTip+cinderTip+scarabTip+tip+'</p><ul>'+report.groups.map(({type,count,hp,shield})=>{const enemy=TD.ENEMIES[type];return '<li><strong>'+count+' × '+enemy.name+'</strong><small>'+hp+' health'+(shield?' · '+shield+' shield':'')+(enemy.armor?' · '+Math.round(enemy.armor*100)+'% armor':'')+'</small></li>';}).join('')+'</ul><small>Starting values per enemy, before combat effects.</small>'+scoutHeroAdvice(report,s)+scoutTools(report)+'</div>':'';
 return '<div class="td-next-wave" id="td-next-wave"><small>INCOMING · WAVE '+report.wave+' · '+mod.name+' · '+report.total+' enemies</small><p class="td-wave-mod muted">'+mod.desc+'</p><div>'+report.groups.map(({type,count})=>'<span style="--enemy:'+TD.ENEMIES[type].color+'">'+TD.ENEMIES[type].symbol+' '+count+' '+TD.ENEMIES[type].name+'</span>').join('')+'</div><button class="td-mini td-recon" data-td-action="waveIntel" aria-expanded="'+!!g.tdWaveIntel+'">'+(g.tdWaveIntel?'Hide enemy details':'Scout next wave')+'</button>'+details+'</div>';
}
function relicPreviewText(s,key,cell){
 const v=TD.relicPreview(s,key,cell);if(!v)return '';
 if(v.kind==='shrine')return 'Shrine '+v.before+' → '+v.after+' lives'+(v.before===v.after?' (already full)':'');
 if(v.kind==='bounty')return 'Shadow bounty '+v.before+' → '+v.after+' gold';
 if(v.kind==='hero')return v.name+' · Basic '+v.before.attackDamage.toFixed(1)+' → '+v.after.attackDamage.toFixed(1)+' · Skill '+v.before.skillDamage.toFixed(1)+' → '+v.after.skillDamage.toFixed(1);
 if(v.kind==='fury')return v.name+' · '+v.before.damage+' → '+v.after.damage+' DMG';
 if(v.kind==='haste')return v.name+' · '+v.before.interval.toFixed(2)+' → '+v.after.interval.toFixed(2)+'s';
 return v.name+' · '+v.before.range.toFixed(2)+' → '+v.after.range.toFixed(2)+' tiles';
}
function relicPanel(s,g){return s.relicChoices.length?'<div class="td-relic-panel"><h3>Choose a relic</h3><small>One blessing for this battle. Preview values before choosing.</small><div>'+s.relicChoices.map(k=>{const r=TD.RELICS[k],preview=relicPreviewText(s,k,g.tdCell);return '<button data-td-relic="'+k+'" style="--relic:'+r.color+'"><b>'+r.symbol+'</b><strong>'+r.name+'</strong><small>'+r.desc+'</small>'+(preview?'<small class="td-relic-preview">'+E(preview)+'</small>':'')+'</button>';}).join('')+'</div></div>':'';}
function heroMoveLabel(s){const h=s.hero;if(!h)return 'Move';if(h.graspLock>0)return 'Locked '+Math.ceil(h.graspLock)+'s';if(h.moveCd>0)return 'Move '+Math.ceil(h.moveCd/TD.heroMovementRecovery(s))+'s';return 'Move';}
function heroPanel(s,g){const h=s.hero;if(!h)return '';const v=TD.HEROES[h.type],well=TD.pathTerrainAt(s,h.cell)?.heroRecovery,rate=Math.round(TD.heroRecovery(s)*100),power=TD.heroCombatStats(h,s);return '<div class="td-hero-panel">'+heroPortrait(h.type,v)+'<div class="td-hero-panel-info"><strong>'+v.name+' <span id="td-hero-lv">Lv. '+h.level+'</span></strong><small>'+v.title+'</small><small class="td-hero-power" id="td-hero-power">Basic '+power.attackDamage.toFixed(1)+' · Skill '+power.skillDamage.toFixed(1)+'</small><small id="td-hero-rate" class="td-hero-rate"'+(rate===100?' hidden':'')+'>Skill recovery · '+rate+'%</small><small id="td-hero-seal" class="td-hero-seal"'+(h.sealTime>0?'':' hidden')+'>▤ Archive seal · skill recovery paused</small><small id="td-hero-grasp-lock" class="td-hero-seal"'+(h.graspLock>0?'':' hidden')+'>≈ Tidal Grasp · movement locked</small><small id="td-hero-leech" class="td-hero-leech"'+(TD.heroLeechSource(s)?'':' hidden')+'>⌁ Rune Leech · skill recovery reduced</small><small id="td-hero-undertow" class="td-hero-leech"'+(TD.heroMovementRecovery(s)<1?'':' hidden')+'>↝ Undertow · move recovery 65%</small><small id="td-hero-anchor" class="td-hero-weaver"'+(TD.heroAnchorSource(s)?'':' hidden')+'>⚓ Tide Lantern · Undertow protection</small><small id="td-hero-weaver" class="td-hero-weaver"'+(TD.heroWeaverSource(s)?'':' hidden')+'>✧ Star Weaver · 20% faster skill recovery</small>'+(well?'<small class="td-hero-terrain">✧ Aurora Well · 25% faster skill recovery</small>':'')+(TD.MAPS[s.map].pathTerrain?.kind==='script'?'<small id="td-hero-script" class="td-hero-terrain">'+(TD.heroAttackFactorAt(s,h.cell)>1?'▤ Scriptorium · basic attacks +30%':'▤ Move onto a Scriptorium Sigil')+'</small>':'')+(TD.MAPS[s.map].buildTerrain?.kind==='relay'?'<small id="td-hero-relays" class="td-hero-terrain">⚙ Powered relays · '+TD.heroRelayCountAt(s,h.cell)+'</small>':'')+'<div class="td-hero-xp"><i id="td-xp" style="width:'+Math.min(100,h.level>=5?100:h.xp%100)+'%"></i></div></div><button class="td-mini '+(g.tdMode==='move'?'active':'')+'" data-td-action="moveHero" id="td-move" '+(h.moveCd>0?'disabled':'')+'>'+heroMoveLabel(s)+'</button><button class="td-skill '+(g.tdMode==='skill'?'active':'')+'" style="--skill:'+v.color+'" data-td-action="heroSkill" id="td-skill" '+(s.phase!=='wave'||h.skillCd>0||s.paused?'disabled':'')+'>'+v.symbol+' <span id="td-skill-text">'+(h.skillCd>0?Math.ceil(h.skillCd)+'s':v.skill)+'</span></button></div>';}
function currentPlan(g){
 return g.tdMode==='plan'?TD.deploymentPlan(g.td,g.tdType,g.tdCell):null;
}
function planPanel(g,coverage){
 const counts=coverage?[...coverage.values()]:[];
 const details=coverage?'<small class="td-coverage-caption" role="status">'+counts.filter(n=>n>0).length+'/'+counts.length+' path tiles covered · '+counts.filter(n=>n>1).length+' in multiple ranges. Numbers show guardians in range at each tile center.</small>':'';

 const s=g.td;if(s.phase!=='build')return '';
 const active=g.tdMode==='plan',p=currentPlan(g),terrain=p&&TD.buildTerrainAt(s,p.cell);
 const limit=TD.guardianLimit(s),full=limit!==null&&s.towers.length>=limit;
 const suggestions=active?TD.placementSuggestions(s,g.tdType):[];
 const hints=suggestions.length?'<div class="td-plan-suggestions"><small>Suggested tiles · '+(g.tdType==='sun'?'Most newly boosted guardians first':g.tdType==='warder'?'Most newly protected guardians first':g.tdType==='pearl'?'Most new Siren protection first':g.tdType==='weaver'?'New hero support first':g.tdType==='tidelantern'?'New Undertow protection first':g.tdType==='gate'?'Most final tiles first':g.tdType==='beacon'?'Most new reveal tiles first':['opalspear','etcher'].includes(g.tdType)?'Most shared Etcher/Spear tiles first':'Most new route coverage first')+'</small><div>'+
  suggestions.map(({cell,newTiles,total,supported,newSupport,warded,newWard,pearled,newPearl,newHero,heroInRange,newAnchor,anchorInRange,gateTiles,revealTiles,newReveal,markOverlap})=>{
   const coord=(cell%TD.COLS+1)+', '+(Math.floor(cell/TD.COLS)+1),spot=TD.buildTerrainAt(s,cell);
   return '<button class="td-mini '+(cell===p?.cell?'active':'')+'" data-td-action="suggestPlacement" data-td-suggest="'+cell+'" aria-pressed="'+(cell===p?.cell)+'"><b>'+coord+'</b><small>'+(g.tdType==='sun'?newSupport+' new boosts · '+supported+' nearby':g.tdType==='warder'?newWard+' new wards · '+warded+' nearby':g.tdType==='pearl'?newPearl+' new range wards · '+pearled+' nearby':g.tdType==='weaver'?(newHero?'Hero boost · ':heroInRange?'Hero in range · ':'Hero outside · ')+total+' path tiles':g.tdType==='tidelantern'?(newAnchor?'New protection · ':anchorInRange?'Hero already protected · ':'Hero outside · ')+total+' path tiles':g.tdType==='gate'?gateTiles+' final · '+total+' in range':g.tdType==='beacon'?newReveal+' new reveal · '+revealTiles+' total':['opalspear','etcher'].includes(g.tdType)?markOverlap+' shared · '+total+' in range':newTiles+' new · '+total+' in range')+'</small>'+(spot?'<small>'+spot.symbol+' '+spot.name+'</small>':'')+'</button>';
  }).join('')+'</div></div>':'';

 const panel=active?'<div class="td-plan-details"><small role="status">'+(p?TD.TOWERS[g.tdType].name+' · '+p.range.toFixed(2)+' range · '+p.damage+' DMG · '+p.covered.length+' path tiles in range · '+p.interval.toFixed(2)+'s per attack'+(p.markOverlapTiles?' · '+p.markOverlapTiles.length+' shared route tiles with '+TD.TOWERS[p.markPartner].name+' (potential mark coverage)':'')+(p.gateTiles?' · '+p.gateTiles.length+' final tiles covered (75% bonus)':'')+(p.revealTiles?' · '+p.newRevealTiles.length+' newly revealed path tiles · '+p.revealTiles.length+' total · '+p.revealRadius.toFixed(2)+' reveal radius':'')+(p.splash?' · '+p.splash.toFixed(2)+' area radius':'')+(p.aura?' · '+p.aura.filter(t=>!t.already).length+' newly supported · '+p.aura.filter(t=>t.already).length+' already boosted':'')+(p.wardAura?' · '+p.wardAura.filter(t=>!t.already).length+' newly protected · '+p.wardAura.filter(t=>t.already).length+' already protected · '+p.warderRadius.toFixed(2)+' protection radius':'')+(p.pearlAura?' · '+p.pearlAura.filter(t=>!t.already).length+' newly range protected · '+p.pearlAura.filter(t=>t.already).length+' already protected · '+p.pearlRadius.toFixed(2)+' protection radius':'')+(p.anchorAura?' · '+(p.anchorAura.inRange?(p.anchorAura.already?'Hero already protected · no stacking':'Hero gains Undertow protection'):'Hero outside protection')+' · '+p.anchorAura.radius.toFixed(2)+' protection radius':'')+(p.heroAura?' · '+(p.heroAura.inRange?(p.heroAura.already?'Hero already supported · no stacking':'Hero gains 20% faster skill recovery'):'Hero outside aura'):'')+(terrain?' · '+terrain.name+' '+terrain.label:'')+(terrain?.heroDamage?(TD.relayActive(s,p.cell)?' · Hero in range':' · Hero outside range'):'')+(full?' · Sell a guardian to free a slot':p.affordable?'':' · Not enough gold'):'Tap an empty build tile to see its range without spending gold.')+'</small><button class="btn secondary" data-td-action="deployPlan" '+(!p?.affordable||full?'disabled':'')+'>'+(p?'Deploy · '+p.cost+' gold':'Deploy')+'</button></div>':'';
 return '<div class="td-plan"><button class="td-mini '+(active?'active':'')+'" data-td-action="plan" aria-pressed="'+active+'">Plan placement</button><button class="td-mini '+(coverage?'active':'')+'" data-td-action="coverage" aria-pressed="'+!!coverage+'">Route coverage</button>'+panel+hints+details+'</div>';
}
function battlePhase(s){
 if(s.phase==='wave')return (s.paused?'Paused':'Defending')+' · Wave '+s.wave;
 if(s.phase==='build')return 'Prepare · Wave '+(s.wave+1);
 return s.phase==='won'?'Defense complete':'Shrine fallen';
}
function shrineCondition(s){return s.lives*4<=s.maxLives?'critical':s.lives*2<=s.maxLives?'low':'stable';}
function shrineLabel(condition){return condition==='critical'?'Shrine critical':condition==='low'?'Shrine damaged':'';}
function wavePercent(s,total){
 if(s.phase!=='wave'||total<=0)return 0;
 const remaining=TD.waveRemaining(s);
 return Math.max(0,Math.min(remaining>0?99:100,Math.round((1-remaining/total)*100)));
}
function starterGuide(s,g){
 if(!g.tdStarter||s.scenario!=='mixed'||!s.fixedKit||s.phase!=='build')return '';
 let title,tip,choice='';
 if(s.wave===0){
  const hasBlade=s.towers.some(t=>t.type==='blade'),hasFrost=s.towers.some(t=>t.type==='frost');
  title='First defense · '+(!hasBlade?'1 / 3':!hasFrost?'2 / 3':'3 / 3');
  tip=!hasBlade?'Blade Guardian is selected. Tap a free tile beside the road to deploy for 70 gold.':!hasFrost?'Nice! Choose Frost Mage and place it near your Blade Guardian to slow enemies.':'Ready? Start wave 1 and watch your guardians defend. You can pause anytime.';
 }else if(s.wave===1){
  title='Wave 1 cleared · Strengthen your defense';
  tip=s.lives<s.maxLives?'Some enemies reached the shrine. Cover a second bend and slow the leading enemies. Tap an existing guardian to upgrade it.':'Your shrine is holding. Add a longer-range Spirit Archer or tap an existing guardian to upgrade it.';
  if(s.gold>=TD.TOWERS.spirit.cost)choice='<button class="td-mini" data-td-quick="spirit">Select Spirit Archer · 125 gold</button>';
 }else{
  title='Final wave · Move your hero';
  tip='Move Akira near a bend or the incoming enemies. When the wave starts, use Dragon Slash on a group. Keep your guardians protecting the last stretch.';
  choice='<button class="td-mini" data-td-action="moveHero">Preview hero position</button>';
 }
 return '<section class="td-starter-guide" aria-label="Beginner training guide"><strong>'+title+'</strong><p>'+tip+'</p>'+choice+'<small>Practice only · No campaign changes</small></section>';
}
function battleStatus(s,exitPending){
 const live=s.phase==='wave',percent=live?wavePercent(s,TD.waveQueue(s.wave,s.map,s.mode,s.scenario).length):0;
 return '<div class="td-battle-status"><div class="td-battle-status-line"><span id="td-battle-phase" role="status" tabindex="-1">'+battlePhase(s)+'</span>'+
  '<strong id="td-shrine-status" data-condition="'+shrineCondition(s)+'" role="status">'+shrineLabel(shrineCondition(s))+'</strong></div>'+
  (live&&s.paused&&!exitPending&&autoPausedBattles.has(s)?'<div class="td-away-pause">'+
   '<p id="td-away-message" role="status">Paused while you were away.</p>'+
   '<button class="td-mini" data-td-action="resumeAway" aria-describedby="td-away-message">Resume wave</button></div>':'')+
  '<div class="td-wave-progress" id="td-wave-meter"'+(live?' role="progressbar" aria-label="Wave progress" aria-valuemin="0" aria-valuemax="100" aria-valuenow="'+percent+'"':' aria-hidden="true"')+'>'+
  '<i id="td-wave-progress" style="width:'+percent+'%"></i></div>'+
  (live?'<div class="td-wave-counts" aria-label="Enemy counts"><span>On field <b id="td-active-count">'+s.enemies.length+'</b></span><span>Incoming <b id="td-incoming-count">'+s.spawnQueue.length+'</b></span><span>Wave <b id="td-wave-percent">'+percent+'%</b></span></div>':'')+'</div>';
}
function exitBattlePanel(g){
 if(!g.tdExitBattle)return '';
 const s=g.td;
 const note=s.mode==='practice'?'This drill cannot be resumed.':
  s.phase==='wave'?'The current wave is not saved. You can return to the last available checkpoint.':
   'You can resume from the last available checkpoint.';
 return '<section class="td-exit-review" aria-labelledby="td-exit-title"><strong id="td-exit-title">Return to maps?</strong>'+
  '<p>'+note+'</p><div>'+action('stayBattle','Stay in battle')+action('leaveBattle','Return to maps')+'</div></section>';
}
function backToMaps(g){
 g.tdExitBattle=null;g.td=null;g.finished=false;g.awarded=false;g.score=0;
}
function guardianBudget(s,g){
 const kind=TD.TOWERS[g.tdType];if(!kind)return '';
 const limit=TD.guardianLimit(s),missing=Math.max(0,kind.cost-s.gold),full=limit!==null&&s.towers.length>=limit;
 return full?'Guardian limit reached. Sell one to deploy.':missing?missing+' more gold needed':'Ready to deploy for '+kind.cost+' gold';
}
const GUARDIAN_ROLES=TD.TOWER_ROLES;
const ROLE_LABELS={all:'All',damage:'Damage',control:'Control',support:'Support'};
const guardianPinsKey='play-earn-td-guardian-pins-v1';
const pinnedGuardians=new Set();
try{const raw=JSON.parse(localStorage.getItem(guardianPinsKey));if(Array.isArray(raw))for(const id of raw)if(typeof id==='string'&&Object.hasOwn(TD.TOWERS,id))pinnedGuardians.add(id);}catch{}
function toggleGuardianPin(id){if(!Object.hasOwn(TD.TOWERS,id))return;if(pinnedGuardians.has(id))pinnedGuardians.delete(id);else pinnedGuardians.add(id);try{localStorage.setItem(guardianPinsKey,JSON.stringify([...pinnedGuardians]));}catch{}}
const QUICK_NAMES={blade:'Blade',frost:'Frost',spirit:'Archer',nova:'Nova',thunder:'Thunder',flame:'Ember',prism:'Prism',bell:'Lotus',gale:'Gale',sun:'Sun',moon:'Moon',tide:'Tide',phoenix:'Phoenix',weaver:'Star',rift:'Rift',harp:'Harp',dial:'Tempo',quill:'Quill',exorcist:'Seal',glacier:'Glacier',cinderblade:'Cinder',obsidian:'Needle',gate:'Gate',twilight:'Twilight',beacon:'Beacon',hunter:'Hunter',warder:'Warder',netter:'Netter',tidelantern:'Tide',pearl:'Pearl',oath:'Oath',etcher:'Etcher',opalspear:'Opal Spear'};
function quickGuardianBar(s,g,targeting){
 const choices=[...new Set([g.tdType,...pinnedGuardians,'blade','frost','spirit'])].filter(id=>Object.hasOwn(TD.TOWERS,id)).slice(0,4);
 return '<section class="td-quick-guardians" aria-label="Quick guardian selection"><div><div class="td-quick-head"><strong>Quick deploy</strong><small>Select, then tap a free tile</small></div><button class="td-mini td-roster-jump" data-td-jump="roster" aria-controls="td-roster-jump">All guardians ›</button></div><div class="td-quick-grid">'+choices.map(id=>{
  const t=TD.TOWERS[id];return '<button class="td-mini" data-td-quick="'+id+'" aria-pressed="'+(g.tdType===id&&!targeting)+'" aria-label="Select '+E(t.name)+' · '+t.cost+' gold" style="--unit:'+t.color+'">'+heroPortrait(id,t)+'<span class="td-quick-copy"><b>'+QUICK_NAMES[id]+'</b><small>'+t.cost+(pinnedGuardians.has(id)?' ★':'')+'</small></span></button>';
 }).join('')+'</div></section>';
}
function filterRosterSearch(g,value){
 if(!g?.td||g.finished)return;g.tdRosterQuery=String(value||'').slice(0,80);
 const cards=root.document?.querySelectorAll?.('.td-towers [data-td-type]')||[];let count=0;
 for(const card of cards){const id=card.dataset.tdType;card.hidden=!guardianMatches(id,TD.TOWERS[id],g.tdRosterQuery);if(!card.hidden)count++;}
 const status=root.document?.getElementById('td-roster-search-count');if(status)status.textContent=count+' of '+Object.keys(TD.TOWERS).length+' guardians · Selection: '+TD.TOWERS[g.tdType].name;
 const empty=root.document?.getElementById('td-roster-search-empty');if(empty)empty.hidden=count>0;
}
function guardianRoster(s,g,targeting){
 const role=Object.hasOwn(ROLE_LABELS,g.tdRoleFilter)?g.tdRoleFilter:'all';
 const affordable=s.phase==='build'&&!!g.tdAffordableOnly,sorted=!!g.tdSortPrice,pins=!!g.tdPinnedOnly;
 const roster=Object.entries(TD.TOWERS).filter(([id,t])=>(role==='all'||GUARDIAN_ROLES[id]===role)&&(!affordable||t.cost<=s.gold)&&(!pins||pinnedGuardians.has(id)));
 if(sorted)roster.sort((a,b)=>a[1].cost-b[1].cost||a[1].name.localeCompare(b[1].name));
 const query=g.tdRosterQuery||'',matched=roster.filter(([id,t])=>guardianMatches(id,t,query));
 return '<div class="td-guardian-filters" role="group" aria-label="Guardian roles">'+Object.entries(ROLE_LABELS).map(([id,label])=>
  '<button class="td-mini" data-td-role-filter="'+id+'" aria-pressed="'+(role===id)+'">'+label+'</button>').join('')+'</div>'+
  '<div class="td-guardian-tools" role="group" aria-label="Guardian budget and sort"><button class="td-mini" data-td-roster-sort="price" aria-pressed="'+sorted+'">Price: low first</button>'+(s.phase==='build'?'<button class="td-mini" data-td-budget-filter="affordable" aria-pressed="'+affordable+'">Affordable only</button>':'')+'<button class="td-mini" data-td-pin-filter="1" aria-pressed="'+pins+'">Pinned only · '+pinnedGuardians.size+'</button></div>'+
  '<div class="td-guardian-search"><label for="td-roster-query">Search deployable guardians</label><div><input id="td-roster-query" data-td-roster-search type="search" maxlength="80" placeholder="Guardian or ability" value="'+E(query)+'"><button class="td-mini" data-td-action="clearRosterQuery">Clear</button></div></div>'+
  '<small class="td-guardian-filter-note" id="td-roster-search-count" role="status">'+matched.length+' of '+Object.keys(TD.TOWERS).length+' guardians · Selection: '+E(TD.TOWERS[g.tdType].name)+'</small>'+
  '<div class="td-towers">'+roster.map(([id,t])=>'<button class="td-tower '+(g.tdType===id&&!targeting?'active':'')+'" style="--unit:'+t.color+'" data-td-type="'+id+'"'+(guardianMatches(id,t,query)?'':' hidden')+'>'+heroPortrait(id,t)+'<strong>'+t.name+(pinnedGuardians.has(id)?' <span aria-hidden="true" class="td-pin-star">★</span>':'')+'</strong><small>'+t.cost+' gold</small></button>').join('')+'</div>'+'<p class="td-guardian-empty" id="td-roster-search-empty" role="status"'+(matched.length?' hidden':'')+'>No guardians match the role, budget, pinned list or search.</p>';
}
function guardianBrief(s,g){
 const kind=TD.TOWERS[g.tdType],stats=TD.stats({type:g.tdType,level:1,cell:-1},s);
 return '<section class="td-guardian-brief" aria-label="Selected guardian details"><div class="td-guardian-brief-head">'+
  heroPortrait(g.tdType,kind)+'<div><strong>'+E(kind.name)+'</strong><small class="td-guardian-role">Role · '+ROLE_LABELS[GUARDIAN_ROLES[g.tdType]]+'</small><small id="td-guardian-budget">'+guardianBudget(s,g)+'</small></div></div>'+
  '<div class="td-guardian-stats"><div><b>'+stats.damage+'</b><small>Damage / hit</small></div><div><b>'+stats.range.toFixed(2)+'</b><small>Range · tiles</small></div><div><b>'+stats.interval.toFixed(2)+'s</b><small>Attack interval</small></div></div>'+
  '<p class="td-description">'+E(kind.desc)+'</p><button class="td-mini td-pin-button" data-td-toggle-pin="'+g.tdType+'" aria-pressed="'+pinnedGuardians.has(g.tdType)+'">'+(pinnedGuardians.has(g.tdType)?'★ Unpin guardian':'☆ Pin guardian')+'</button><small>Level 1 with current bonuses; tile effects, nearby Sun Heralds, enemy armor and upgrades may change results.</small></section>';
}
const blueprintKey='play-earn-td-formation-blueprints-v1';
function readBlueprints(){
 try{const raw=JSON.parse(localStorage.getItem(blueprintKey)||'{}'),valid={};if(!raw||Array.isArray(raw)||typeof raw!=='object')return valid;
  for(let i=0;i<TD.MAPS.length;i++){const p=TD.validateFormationBlueprint(raw[i]);if(p&&p.map===i)valid[i]=p;}
  return valid;
 }catch{return {};}
}
function saveBlueprint(s){
 const p=TD.formationBlueprint(s);if(!p)return false;
 try{const all=readBlueprints();all[p.map]={version:p.version,map:p.map,units:p.units};localStorage.setItem(blueprintKey,JSON.stringify(all));return true;}catch{return false;}
}
function blueprintLibrary(g,plans){
 const list=Object.values(plans);
 if(!list.length&&!g.tdBlueprintLibraryNotice)return '';
 const open=!!g.tdBlueprintLibraryOpen;
 return '<section class="td-blueprint-library" aria-label="Saved formation blueprints"><button class="td-mini" data-td-action="blueprintLibrary" aria-expanded="'+open+'" aria-controls="td-blueprint-library-list">Saved blueprints · '+list.length+'</button><div id="td-blueprint-library-list"'+(open?'':' hidden')+'>'+list.map(p=>{
  const key=JSON.stringify(p),selected=g.tdBlueprintLibraryMap===p.map,confirm=g.tdBlueprintDelete===key;
  return '<article><div><strong>'+E(TD.MAPS[p.map].name)+'</strong><small>'+p.units.length+' guardians · '+p.cost+' gold</small></div><button class="td-mini" data-td-action="viewBlueprint" data-td-plan="'+p.map+'" aria-expanded="'+selected+'">'+(selected?'Hide plan':'View plan')+'</button>'+(selected?'<ul class="td-blueprint-units">'+p.units.map(u=>'<li>'+E(TD.TOWERS[u.type].name)+' · '+(u.cell%TD.COLS+1)+', '+(Math.floor(u.cell/TD.COLS)+1)+' · '+E(TARGET_COPY[u.target]?.[0]||'First')+'</li>').join('')+'</ul>'+(confirm?'<small>Delete this local blueprint? Campaign and battle are unchanged.</small><div><button class="td-mini" data-td-action="deleteBlueprint" data-td-plan="'+p.map+'">Delete blueprint</button><button class="td-mini" data-td-action="cancelDeleteBlueprint">Keep blueprint</button></div>':'<button class="td-mini" data-td-action="askDeleteBlueprint" data-td-plan="'+p.map+'">Remove plan</button>'):'')+'</article>';
 }).join('')+(g.tdBlueprintLibraryNotice?'<small role="status">'+E(g.tdBlueprintLibraryNotice)+'</small>':'')+'</div></section>';
}
function blueprintPanel(s,g){
 if(s.mode!=='campaign'||s.phase!=='build')return '';
 const saved=readBlueprints()[s.map],draft=TD.formationBlueprint(s);
 if(!saved&&!draft)return '';
 const same=saved&&draft&&JSON.stringify(saved.units)===JSON.stringify(draft.units),canDeploy=!!saved&&!s.towers.length&&s.wave===0,affordable=canDeploy&&s.gold>=saved.cost,deployConfirmed=canDeploy&&g.tdConfirmDeployBlueprint===JSON.stringify(saved);
 return '<div class="td-blueprint" aria-label="Formation blueprint"><strong>Formation blueprint</strong><small>Local per realm · level 1 placements and target priorities only.</small>'+
  (saved?'<small>Saved: '+saved.units.length+' guardians · '+saved.cost+' base gold</small>':'<small>No blueprint saved for this realm.</small>')+
  (draft&&!same?(saved&&g.tdConfirmBlueprint?'<small>Replace the previous blueprint?</small><div><button class="td-mini" data-td-action="confirmBlueprint">Replace blueprint</button><button class="td-mini" data-td-action="cancelBlueprint">Keep saved blueprint</button></div>':'<button class="td-mini" data-td-action="saveBlueprint">'+(saved?'Update blueprint':'Save blueprint')+'</button>'):'')+
  (canDeploy?(deployConfirmed?'<small>Deploy all '+saved.units.length+' level-one guardians for '+saved.cost+' gold? Existing formations are never overwritten.</small><ul class="td-blueprint-units">'+saved.units.map(u=>'<li>'+E(TD.TOWERS[u.type].name)+' · '+(u.cell%TD.COLS+1)+', '+(Math.floor(u.cell/TD.COLS)+1)+' · '+E(TARGET_COPY[u.target]?.[0]||'First')+'</li>').join('')+'</ul><div><button class="td-mini" data-td-action="confirmDeployBlueprint" '+(affordable?'':'disabled')+'>Deploy all · '+saved.cost+' gold</button><button class="td-mini" data-td-action="cancelDeployBlueprint">Cancel deployment</button></div>':'<button class="td-mini" data-td-action="previewDeployBlueprint">Preview deployment · '+saved.cost+' gold</button>'):'')+
  (canDeploy&&!affordable?'<small>'+Math.max(0,saved.cost-s.gold)+' more gold needed. Nothing will be deployed.</small>':'')+
  (g.tdBlueprintNotice?'<small role="status">'+E(g.tdBlueprintNotice)+'</small>':'')+'</div>';
}
function formationReview(s,g){
 const open=!!g.tdFormationOpen, towers=[...s.towers].sort((a,b)=>a.cell-b.cell);
 const total=towers.reduce((sum,t)=>sum+t.spent,0),limit=TD.guardianLimit(s),picked=g.tdMode==='build'?TD.towerAt(s,g.tdCell):null;
 const roles=Object.entries(ROLE_LABELS).filter(([id])=>id!=='all').map(([id,label])=>'<span><b>'+towers.filter(t=>GUARDIAN_ROLES[t.type]===id).length+'</b> '+label+'</span>').join('');
 const rows=towers.map(t=>{const coord=(t.cell%TD.COLS+1)+', '+(Math.floor(t.cell/TD.COLS)+1),active=g.tdCell===t.cell&&g.tdMode==='build';
  return '<button class="td-formation-unit" data-td-formation-cell="'+t.cell+'" aria-pressed="'+active+'">'+heroPortrait(t.type,TD.TOWERS[t.type])+'<span><b>'+E(TD.TOWERS[t.type].name)+'</b><small>Lv. '+t.level+' · '+coord+'</small><small class="td-formation-priority">'+E(TARGET_COPY[t.target]?.[0]||'First')+' · '+E(ROLE_LABELS[GUARDIAN_ROLES[t.type]])+'</small></span></button>';
 }).join('');
 return '<section class="td-formation-review" aria-label="Deployed formation"><div class="td-formation-head"><div><strong>Formation · '+towers.length+(limit===null?'':'/'+limit)+'</strong><small>'+total+' gold invested</small></div><button class="td-mini" data-td-action="formationReview" aria-expanded="'+open+'" aria-controls="td-formation-list">'+(open?'Hide formation':'Review formation')+'</button></div><div id="td-formation-list"'+(open?'':' hidden')+'>'+(open?(rows||'<p>No guardians deployed yet.</p>'):'')+'</div>'+(open&&towers.length?'<div class="td-formation-roles" aria-label="Formation role counts">'+roles+'</div>':'')+(open?blueprintPanel(s,g):'')+(picked?'<button class="td-mini td-inspect-guardian" data-td-action="inspectGuardian">Inspect '+E(TD.TOWERS[picked.type].name)+' · Lv. '+picked.level+'</button>':'')+'</section>';
}
function waveControls(s){
 return '<div class="td-wave-controls" role="group" aria-label="Wave controls"><button class="btn td-launch" data-td-action="wave" '+(s.phase==='wave'?'disabled':'')+'>'+(s.phase==='wave'?'Wave in progress':'Start wave '+(s.wave+1))+'</button>'+
 '<button class="td-mini" data-td-action="pause" aria-label="'+(s.paused?'Resume battle':'Pause battle')+'" '+(s.phase!=='wave'?'disabled':'')+'>'+(s.paused?'▶ Resume':'Ⅱ')+'</button>'+
 '<button class="td-mini" data-td-action="speed" aria-label="Battle speed '+s.speed+' times">'+s.speed+'×</button></div>';
}
function html(g){
 if(!g.td)return choose(g);settle(g);const s=g.td,map=TD.MAPS[s.map],selected=TD.towerAt(s,g.tdCell);if(g.finished)return result(g);if(s.phase==='build')checkpoint(s);
 const targeting=['move','skill'].includes(g.tdMode),limit=TD.guardianLimit(s),objective=TD.practiceObjective(s);
 const coverage=s.phase==='build'&&g.tdCoverage?new Map(TD.routeCoverage(s).map(({cell,count})=>[cell,count])):null;
 const buildTerrain=map.buildTerrain&&TD.BUILD_TERRAIN[map.buildTerrain.kind];
 const pathTerrain=map.pathTerrain&&TD.PATH_TERRAIN[map.pathTerrain.kind];
 const occupants=new Map(s.towers.map(t=>[t.cell,t]));
 return '<section class="td-game td-ascension" data-effects="'+(motionReduced()?'calm':'full')+'"><div class="td-game-head" style="--realm-accent:'+map.color+'"><div class="td-realm-heading">'+realmSeal(s.map)+'<div><small class="td-act">SHADOW SIEGE · '+TD.DIFFICULTIES[s.difficulty].name.toUpperCase()+'</small><h2>'+map.name+'</h2></div></div><div class="td-head-tools">'+soundButton()+action('campaign','Maps')+'</div></div>'+exitBattlePanel(g)+checkpointWarning(s,!g.tdExitBattle)+battleSettings(g)+'<div class="td-hud"><div><small>WAVE</small><b id="td-wave">'+s.wave+'/'+(s.mode==='survival'?'∞':s.totalWaves)+'</b></div><div><small>GOLD</small><b id="td-gold" class="gold">'+s.gold+'</b></div><div><small>SHRINE</small><b id="td-lives">'+s.lives+'/'+s.maxLives+'</b></div><div><small>KO</small><b id="td-kills">'+s.kills+'</b></div></div>'+battleStatus(s,!!g.tdExitBattle)+starterGuide(s,g)+waveControls(s)+'<div id="td-battlefield-jump" tabindex="-1" role="region" aria-label="Battlefield and deployment grid" class="td-field '+(targeting?'td-targeting':'')+'" style="--map-color:'+map.color+'"><canvas id="td-canvas" width="600" height="480" aria-label="Battlefield"></canvas><div class="td-grid">'+Array.from({length:TD.COLS*TD.ROWS},(_,i)=>battleCell(s,i,targeting,occupants.get(i),coverage,g.tdMode==='move'&&s.phase==='build')).join('')+'</div><div id="td-boss-bar" class="td-boss-bar" hidden><span class="td-boss-head"><b id="td-boss-name">VOID LORD</b><small id="td-boss-phase" role="status" aria-atomic="true"></small><small id="td-boss-countdown" class="td-boss-countdown" aria-label="Boss charge time remaining" hidden></small></span><div class="td-boss-track" id="td-boss-health" role="meter" aria-label="Void Lord health" aria-valuemin="0" aria-valuemax="100"><i id="td-boss-life"></i><span aria-hidden="true" class="td-boss-thresholds"></span></div><div class="td-boss-track td-boss-shield" id="td-boss-shield" role="meter" aria-label="Void Lord shield" aria-valuemin="0" aria-valuemax="100" hidden><i id="td-boss-shield-fill"></i></div><p id="td-eclipse-alert" class="td-eclipse-alert" role="status" hidden>Warding · Hit with a hero skill!</p><small id="td-reef-chorus-hint" class="td-reef-chorus-hint" hidden></small></div><div class="td-pause-overlay" id="td-paused" '+(s.paused?'':'hidden')+'>PAUSED</div></div>'+(targeting?'<div class="td-field-hint">'+(g.tdMode==='move'?(s.phase==='build'?(map.buildTerrain?.kind==='relay'?'Select hero destination · ⚙ marks powered relays':(map.pathTerrain?.kind==='script'?'Select hero destination · ⚔ marks attack strength':'Select hero destination · % marks skill recovery')):'Select hero destination'):(s.hero?.type==='hana'?'Tap a highlighted tile. Numbers show foes and + guardians with attack cooldown remaining.' :s.hero?.type==='aiko'?'Tap a highlighted tile. Numbers show foes and + guardians gaining 20% range for 4s.':s.hero?.type==='mira'?'Tap a highlighted tile. A real hit refreshes movement unless Tidal Grasp is active.':'Tap a highlighted tile. The number shows enemies in the best zones.'))+(g.tdMode==='move'?'<span id="td-grasp-move-hint" class="td-grasp-move-hint" hidden>✓ Outside Tidal Grasp now · stay out 0.8s.</span>':'')+' · '+action('cancelTarget','Cancel')+'</div>':'') +quickGuardianBar(s,g,targeting)+(s.phase==='build'&&buildTerrain?'<small class="td-terrain-note">'+buildTerrain.symbol+' '+buildTerrain.name+' · '+buildTerrain.label+' for the guardian on that tile</small>':'')+(pathTerrain?'<small class="td-terrain-note td-path-note">'+pathTerrain.symbol+' '+pathTerrain.name+' · '+pathTerrain.label+'</small>':'')+(map.burnStopsRegen?'<small class="td-terrain-note td-forest-note">♨ '+FOREST_FIRE_NOTE+'</small>':'')+(s.mode==='practice'?'<small class="td-terrain-note">Training Grounds · '+TD.PRACTICE_SCENARIOS[s.scenario].name+(s.fixedKit?' · Fixed kit':'')+(Number.isInteger(s.dailyDay)?' · Daily drill':'')+' · No permanent rewards</small>':'')+(limit!==null?'<p class="td-terrain-note" id="td-guardian-limit">'+s.towers.length+'/'+limit+' guardians deployed</p>':'')+(objective?'<p class="td-terrain-note" id="td-practice-goal">'+E(objective.label)+' <strong id="td-practice-detail">'+E(objective.detail)+'</strong></p>':'')+heroPanel(s,g)+formationReview(s,g)+planPanel(g,coverage)+'<p id="td-notice" class="td-notice">'+E(s.notice)+'</p>'+waveSummary(s)+waveInfo(s,g)+enemyMarkLegend() +relicPanel(s,g)+(s.relics.length?'<div class="td-relics">'+s.relics.map(k=>'<span style="--relic:'+TD.RELICS[k].color+'" title="'+TD.RELICS[k].desc+'">'+TD.RELICS[k].symbol+' '+TD.RELICS[k].name+'</span>').join('')+'</div>':'')+
 upgradePanel(s,selected)+'<div class="td-select"><div class="td-roster-heading"><h3 id="td-roster-jump" tabindex="-1">Deploy guardians</h3><button class="td-mini td-field-jump" data-td-jump="field" aria-controls="td-battlefield-jump">↑ Battlefield</button></div>'+guardianRoster(s,g,targeting)+guardianBrief(s,g)+'</div></section>';
}
function stop(){
 if(battleVisibilityHandler){
  root.document?.removeEventListener?.('visibilitychange',battleVisibilityHandler);
  battleVisibilityHandler=null;
 }
 if(raf!==null&&typeof cancelAnimationFrame==='function')cancelAnimationFrame(raf);raf=null;active=null;canvas=null;context=null;base=null;last=acc=0;}
function circ(c,x,y,r,fill,stroke,lw=2){c.beginPath();c.arc(x,y,r,0,Math.PI*2);if(fill){c.fillStyle=fill;c.fill();}if(stroke){c.strokeStyle=stroke;c.lineWidth=lw;c.stroke();}}
function ellipse(c,x,y,rx,ry,fill,stroke,lw=2){c.beginPath();c.ellipse(x,y,rx,ry,0,0,Math.PI*2);if(fill){c.fillStyle=fill;c.fill();}if(stroke){c.strokeStyle=stroke;c.lineWidth=lw;c.stroke();}}
function poly(c,points,fill,stroke,lw=1.8){c.beginPath();points.forEach(([x,y],i)=>i?c.lineTo(x,y):c.moveTo(x,y));c.closePath();if(fill){c.fillStyle=fill;c.fill();}if(stroke){c.strokeStyle=stroke;c.lineWidth=lw;c.stroke();}}
function line(c,x,y,a,b,color,w=2){c.beginPath();c.moveTo(x,y);c.lineTo(a,b);c.strokeStyle=color;c.lineWidth=w;c.lineCap='round';c.stroke();}
function label(c,text,x,y,color,size){c.font='bold '+size+'px system-ui';c.fillStyle=color;c.textAlign='center';c.textBaseline='middle';c.fillText(text,x,y);}
// Palette + material for each campaign realm, independent of simulation and hitboxes.
const ROUTE_STYLES=[
 ['stone','#ffcfbb'],['rails','#b4d0ff'],['wood','#ffc993'],['ice','#d6fcff'],
 ['roots','#b3f3bd'],['runes','#dcbaff'],['wood','#73f0ef'],['basalt','#ffbe7a'],
 ['stone','#92ffbc'],['ice','#a2adff'],['rails','#ff9ecb'],['runes','#ffd18d'],['ice','#9af8e4'],['brass','#f9ce91'],['script','#dbdaff'],['frostglass','#9ce8e0'],['emberglass','#ffc38e'],['prismforge','#d7b6ff'],['dawnwatch','#ffd49b'],['lunarglass','#cbd7ff'],['briarcrown','#d2ec9b'],['abyssal','#7fe3e4'],['abyssal','#ffb9d6'],['prismforge','#d6c2fa'],['prismforge','#efc2f3'],
];
function pathDraw(c,s){
 const m=TD.MAPS[s.map],p=s.path,[material,light]=ROUTE_STYLES[s.map]||ROUTE_STYLES[0];
 function stroke(w,col){
  c.beginPath();p.forEach(([x,y],i)=>(i?c.lineTo((x+.5)*60,(y+.5)*60):c.moveTo((x+.5)*60,(y+.5)*60)));
  c.lineCap='round';c.lineJoin='round';c.strokeStyle=col;c.lineWidth=w;c.stroke();
 }
 stroke(59,'#090c19bb');stroke(54,light+'99');stroke(49,m.road);stroke(41,'#11132426');
 for(let i=1;i<p.length-1;i++){
  const [x,y]=p[i],[ax,ay]=p[i-1],[bx,by]=p[i+1],n=((i*53+s.map*17)%7)-3;
  const turn=ax!==bx&&ay!==by;
  c.save();c.translate(x*60+30,y*60+30);c.rotate(Math.atan2(by-y,bx-x));
  c.globalAlpha=.72;
  switch(material){
  case 'stone':
   for(let k=-1;k<=1;k++){
    const seam=k*13+n;
    line(c,seam,-20,seam,18,'#2d233c88',1.4);
    line(c,seam+1,-20,seam+1,18,light+'88',1);
   }
   line(c,-24,n,24,n,'#503b4988',1.25);break;
  case 'rails':
   for(const side of [-1,1]){
    line(c,-19,side*18,19,side*18,'#111525cc',4);
    line(c,-17,side*18,17,side*18,light,1.3);
   }
   for(const xx of [-14,0,14])line(c,xx,-13,xx,13,'#1a18396b',1.6);
   break;
  case 'wood':
   for(const xx of [-20,-9,3,15]){
    line(c,xx,-20,xx+n*.45,20,'#2c223c90',2);
    line(c,xx+2,-19,xx+2+n*.45,18,light+'66',1);
   }
   for(const side of [-1,1]){circ(c,-18,side*16,1.3,'#1b142a');circ(c,16,side*16,1.3,'#1b142a');}
   break;
  case 'ice':
   poly(c,[[-22,-12],[n,-19],[18,0],[5,17],[-13,15]],light+'62','#527091',1);
   line(c,-19,-8,n,2,light,1.6);line(c,n,2,14,-13,'#476587',1.1);
   line(c,n,2,-4,16,'#476587',1.1);break;
  case 'roots':
   for(const side of [-1,1]){
    line(c,-19,side*19,-9,side*13,'#314138',2.2);
    line(c,-9,side*13,12,side*17,'#314138',1.7);
    for(let k=0;k<3;k++)ellipse(c,-17+k*15,side*(18+k%2*2),4,2,light+'aa');
   }
   break;
  case 'prismforge':
   for(const xx of [-15,0,15]){poly(c,[[xx,-18],[xx+7,-7],[xx,4],[xx-7,-7]],light+'88','#34416b',1);poly(c,[[xx,6],[xx+6,13],[xx,20],[xx-6,13]],'#a6e6df88','#504571',1);}
   line(c,-22,0,22,0,'#e2bbff88',1.4);break;
  case 'abyssal':
   for(const side of [-1,1]){line(c,-22,side*18,22,side*18,'#284860',3);for(const xx of [-16,0,16])circ(c,xx,side*17,3,light+'99','#395f6c',1);}
   for(const x of [-12,0,12]){line(c,x-6,-7,x,0,'#b5e9e588',1.5);line(c,x,0,x+6,-7,'#b5e9e588',1.5);}
   line(c,-21,10,21,10,'#4f8d9b',2);break;
  case 'briarcrown':
   for(const side of [-1,1]){line(c,-22,side*17,22,side*17,'#536344',3);for(const xx of [-15,0,15])poly(c,[[xx-5,side*10],[xx+6,side*16],[xx-5,side*23]],light+'99','#486450',1);}
   circ(c,0,0,10,null,'#e8f4b877',1.5);line(c,-16,0,16,0,'#d2ec9b88',1.5);break;
  case 'lunarglass':
   for(const side of [-1,1]){line(c,-22,side*18,22,side*18,'#373957',3);for(const xx of [-18,-6,6,18])circ(c,xx,side*16,2.5,light+'bb','#545f8b',1);}
   circ(c,0,0,13,null,'#cbd7ff77',1.5);line(c,-16,0,16,0,'#e5efff88',1.5);break;
  case 'dawnwatch':
   for(const side of [-1,1]){line(c,-22,side*18,22,side*18,'#715650',3);for(const xx of [-12,12])poly(c,[[xx-6,side*14],[xx+6,side*14],[xx+3,side*21],[xx-3,side*21]],light+'bb','#775b57',1);}
   line(c,-16,-11,16,11,'#f6d39b88',2);line(c,-16,11,16,-11,'#f6d39b88',2);break;
 case 'emberglass':
   for(const side of [-1,1]){line(c,-22,side*17,22,side*17,'#492e46',3);for(const xx of [-16,0,16])poly(c,[[xx-5,side*14],[xx,side*22],[xx+5,side*14]],light+'aa','#7d4857',1);}
   line(c,-20,-14,20,14,'#ffe0a477',2);line(c,-20,14,20,-14,'#b4dfff88',1.3);break;
  case 'frostglass':
   for(const side of [-1,1]){line(c,-21,side*18,21,side*18,'#1c4654',3);for(const xx of [-15,0,15])poly(c,[[xx-4,side*12],[xx,side*21],[xx+4,side*12]],light+'bb','#397789',1);}
   line(c,-17,-10,17,10,'#d8ffff77',1.5);line(c,-15,10,15,-10,'#d8ffff77',1.5);break;
  case 'script':
   for(const side of [-1,1]){line(c,-22,side*18,22,side*18,'#231f39',3);for(const xx of [-17,-5,7,19]){line(c,xx-2,side*13,xx+2,side*17,light,1.5);line(c,xx+2,side*17,xx+5,side*13,'#766d99',1);}}
   for(const xx of [-14,14]){poly(c,[[xx-5,-7],[xx+4,-9],[xx+6,6],[xx-4,8]],'#a4a7da90','#3d3b62',1);line(c,xx-1,-4,xx+2,3,light,1.4);}break;
  case 'brass':
   for(const side of [-1,1]){line(c,-22,side*19,22,side*19,'#3c2d36',4);line(c,-21,side*18,21,side*18,light,1.3);for(const xx of [-18,0,18])circ(c,xx,side*15,2,'#f8cc88','#514044',1);}
   for(const xx of [-12,12]){line(c,xx,-13,xx,13,'#59424e',2);line(c,xx+2,-12,xx+2,12,'#f8cc8866',1);}break;
  case 'basalt':
   for(let k=0;k<3;k++){
    const xx=-18+k*16+n;
    poly(c,[[xx-6,-16+k*9],[xx+5,-18+k*10],[xx+10,-7+k*9],[xx,-3+k*8]],'#443447',light+'99',1);
   }
   break;
  default:
   for(const side of [-1,1]){
    poly(c,[[0,side*9],[5,side*15],[0,side*22],[-5,side*15]],light+'77','#261335',1.4);
    line(c,-17,side*17,-9,side*17,light,1.5);line(c,9,side*17,17,side*17,light,1.5);
   }
  }
  // At corners and periodic intervals, point toward the next tile, not the previous tile.
  if(turn||i%4===2){
   c.globalAlpha=.92;ellipse(c,0,0,10,8,'#14152bcb');
   line(c,-3,-4,2,0,'#fff4d6',1.7);line(c,2,0,-3,4,'#fff4d6',1.7);
  }
  c.restore();
 }
}
const REALM_LANDMARKS=[
 ['torii','#783554','#ffc8df'],['lantern','#253759','#ffd691'],
 ['forge','#792f36','#ffb56e'],['crystal','#355377','#bdf5ff'],
 ['grove','#2d5a46','#aaf2ad'],['rift','#432d63','#d6b5ff'],
 ['gantry','#19485d','#73f0ef'],['forge','#56303e','#ffeeab'],
 ['grove','#375649','#ebff8f'],['crystal','#43417a','#d2bfff'],
 ['gantry','#4f3159','#ffadc5'],['rift','#4e304e','#ffd688'],['crystal','#245869','#a9f8df'],['clock','#60404d','#f9ce91'],['archive','#383764','#e6e0ff'],['frostspire','#225567','#bfffea'],['emberglass','#613c58','#ffe0aa'],['prismforge','#464b75','#d5edff'],['dawnwatch','#7d594d','#ffe0a7'],['lunarglass','#454b76','#dceaff'],['briarcrown','#365f4b','#ebf6bf'],['abyssal','#294c66','#b5f9e9'],
];
function realmLandmark(c,cell,map,isGoal,s){
 const [kind,deep,light]=REALM_LANDMARKS[s.map]||REALM_LANDMARKS[0];
 const ink='#151327',trim=map.color;
 const [x,y]=cell;
 c.save();c.translate(x*60+30,y*60+30);
 ellipse(c,0,17,25,9,'#0c0d1ab0');
 if(isGoal){
  poly(c,[[-23,13],[-18,6],[18,6],[23,13],[19,20],[-19,20]],deep,ink,2);
  line(c,-16,13,16,13,trim,1.5);
 }else{
  ellipse(c,0,10,23,13,deep,ink,2);
  ellipse(c,0,10,18,8,null,light+'a0',1.5);
 }
 switch(kind){
 case 'torii':
  for(const side of [-1,1]){
   line(c,side*15,-20,side*16,12,ink,8);line(c,side*15,-20,side*16,12,deep,5);
   line(c,side*15,-17,side*15,1,trim,1);
  }
  poly(c,[[-23,-21],[-19,-24],[-12,-21],[12,-21],[19,-24],[23,-21],[18,-15],[-18,-15]],trim,ink,2);
  line(c,-18,-9,18,-9,deep,4);break;
 case 'lantern':
  poly(c,[[-22,-13],[0,-25],[22,-13],[14,-10],[-14,-10]],deep,ink,2);
  line(c,-15,-12,15,-12,trim,1.5);
  for(const side of [-1,1]){
   line(c,side*16,-11,side*16,11,ink,5);
   c.fillStyle=light;c.fillRect(side*17-4,-6,8,8);
   c.strokeStyle=deep;c.strokeRect(side*17-4,-6,8,8);
  }
  break;
 case 'forge':
  poly(c,[[-24,12],[-22,-11],[-12,-23],[12,-23],[22,-11],[24,12],[13,11],[12,-6],[6,-12],[-6,-12],[-12,-6],[-13,11]],deep,ink,2.4);
  for(const side of [-1,1]){
   poly(c,[[side*18,8],[side*21,-6],[side*15,-1],[side*16,3]],trim);
   line(c,side*19,-8,side*11,-20,light+'aa',1.4);
  }
  break;
 case 'crystal':
  for(const side of [-1,1]){
   const offset=s.map===9?3:0;
   poly(c,[[side*22,11],[side*(18+offset),-19],[side*8,-25+offset],[side*9,10],[side*14,15]],deep,ink,2);
   poly(c,[[side*(18+offset),-19],[side*8,-25+offset],[side*12,7],[side*15,0]],trim,light,1);
   poly(c,[[side*24,9],[side*22,-8],[side*17,10]],light,deep,1);
  }
  break;
 case 'grove':
  for(const side of [-1,1]){
   const big=s.map===8;
   poly(c,[[side*23,12],[side*14,1],[side*17,-17],[side*9,-22],[side*6,-17],[side*12,-10],[side*9,1],[side*14,12]],deep,ink,2);
   if(big)poly(c,[[side*10,-18],[side*14,-25],[side*21,-22],[side*21,-16]],trim,ink,1);
   else for(let i=0;i<3;i++)ellipse(c,side*(11+i*4),-18+i%2*4,5,3,i===0?light:trim);
  }
  break;
  case 'prismforge':
  for(const side of [-1,1]){poly(c,[[side*24,13],[side*22,-15],[side*14,-24],[side*7,-12],[side*7,13]],deep,ink,2);poly(c,[[side*15,-17],[side*20,-5],[side*15,5],[side*10,-5]],light,ink,1.3);}
  poly(c,[[0,-26],[11,-15],[9,0],[0,11],[-9,0],[-11,-15]],trim,ink,2);line(c,-8,-12,8,-12,light,1.5);line(c,0,-25,0,9,light,1.6);break;
 case 'abyssal':
  for(const side of [-1,1]){poly(c,[[side*24,15],[side*23,-7],[side*16,-23],[side*10,-7],[side*8,15]],deep,ink,2);circ(c,side*16,-11,5,light,ink,1.2);}
  line(c,0,-23,0,7,light,3);line(c,-9,-16,9,-16,trim,2);line(c,-12,4,0,10,light,2);line(c,0,10,12,4,light,2);break;
 case 'briarcrown':
  for(const side of [-1,1]){poly(c,[[side*24,14],[side*23,-11],[side*14,-25],[side*8,-9],[side*8,14]],deep,ink,2);poly(c,[[side*15,-16],[side*21,-7],[side*15,1],[side*10,-7]],light,ink,1.3);}
  poly(c,[[-13,-21],[-6,-13],[0,-26],[6,-13],[13,-21],[9,3],[-9,3]],trim,ink,2);line(c,-9,6,9,6,light,2);break;
 case 'lunarglass':
  for(const side of [-1,1]){poly(c,[[side*23,14],[side*22,-8],[side*14,-23],[side*7,-8],[side*7,14]],deep,ink,2);line(c,side*15,-17,side*15,7,light,1.8);}
  circ(c,0,-13,13,light,ink,2);circ(c,4,-17,11,deep);line(c,-12,8,12,8,trim,2);break;
 case 'dawnwatch':
  for(const side of [-1,1]){poly(c,[[side*24,15],[side*24,-16],[side*18,-16],[side*18,-24],[side*12,-24],[side*12,-16],[side*7,-16],[side*7,15]],deep,ink,2);line(c,side*17,-12,side*17,8,trim,2);}
  circ(c,0,-15,10,light,ink,1.5);for(let i=0;i<8;i++){const a=i*Math.PI/4;line(c,Math.cos(a)*12,-15+Math.sin(a)*12,Math.cos(a)*16,-15+Math.sin(a)*16,light,1.3);}break;
 case 'emberglass':
  for(const side of [-1,1]){poly(c,[[side*23,13],[side*23,-10],[side*16,-25],[side*9,-10],[side*9,13]],deep,ink,2);poly(c,[[side*16,-21],[side*11,-5],[side*16,7],[side*21,-5]],light,ink,1.3);}
  poly(c,[[0,-26],[10,-9],[0,6],[-10,-9]],trim,ink,2);line(c,-10,9,10,9,light,2);break;
 case 'frostspire':
  for(const side of [-1,1]){poly(c,[[side*22,13],[side*22,-10],[side*15,-26],[side*8,-10],[side*8,13]],deep,ink,2);line(c,side*15,-21,side*15,7,light,2);}
  poly(c,[[0,-27],[8,-15],[0,-4],[-8,-15]],light,ink,2);line(c,-10,4,10,4,trim,2);break;
 case 'archive':
  for(const side of [-1,1]){poly(c,[[side*23,13],[side*23,-15],[side*15,-24],[side*9,-15],[side*9,13]],deep,ink,2);line(c,side*18,-12,side*18,9,trim,2);for(let y=-8;y<8;y+=7)line(c,side*20,y,side*14,y,light,1.4);}
  poly(c,[[-13,-14],[-6,-17],[0,-12],[6,-17],[13,-14],[13,-1],[6,-4],[0,0],[-6,-4],[-13,-1]],light,ink,1.8);line(c,0,-12,0,-1,deep,1.5);break;
 case 'clock':
  circ(c,0,-5,22,deep,ink,2);circ(c,0,-5,16,ink,light,2);
  for(let i=0;i<8;i++){const a=Math.PI*i/4,xx=Math.cos(a)*21,yy=-5+Math.sin(a)*21;poly(c,[[xx-3,yy-3],[xx+3,yy-3],[xx+3,yy+3],[xx-3,yy+3]],trim,ink,1);}
  line(c,0,-5,0,-16,light,2);line(c,0,-5,8,-1,light,2);break;
 case 'gantry':
  for(const side of [-1,1]){
   poly(c,[[side*23,13],[side*22,-12],[side*14,-19],[side*9,-17],[side*13,-10],[side*13,13]],deep,ink,2);
   line(c,side*18,-9,side*18,3,light,2);
  }
  line(c,-15,-17,15,-17,ink,6);line(c,-12,-17,12,-17,trim,2.2);
  if(s.map===10){line(c,0,-17,0,-25,ink,3);circ(c,0,-24,2,light);}
  break;
 default:
  circ(c,0,-5,22,deep,ink,2.5);
  for(let i=0;i<6;i++){
   const a=Math.PI*i/3,xx=Math.cos(a)*20,yy=-5+Math.sin(a)*20;
   poly(c,[[xx-4,yy],[xx,yy-4],[xx+4,yy],[xx,yy+4]],light,ink,1);
  }
  circ(c,0,-5,15,ink,trim,1.7);
 }
 // Common markers remain legible across every theme.
 if(isGoal){
  circ(c,0,1,10,ink,trim,1.4);
  poly(c,[[0,-7],[6,-2],[4,5],[0,8],[-4,5],[-6,-2]],light,deep,1);
  line(c,0,-3,0,4,'#fff7dc',2);
 }else{
  circ(c,0,1,10,ink,trim,1.4);
  line(c,-3,-4,3,1,'#fff7dc',2);line(c,3,1,-3,6,'#fff7dc',2);
 }
 c.restore();
}
function scenery(c,m){
 const g=c.createLinearGradient(0,0,0,480);g.addColorStop(0,m.color+'55');g.addColorStop(.55,m.ground);g.addColorStop(1,'#090b20');c.fillStyle=g;c.fillRect(0,0,600,480);
 for(let i=0;i<9;i++){const x=i*83-35,h=55+(i*47)%105;
 if(m.theme==='moon'){c.fillStyle='#11182b';c.fillRect(x,0,55,h);for(let j=12;j<h-8;j+=17)for(let k=8;k<48;k+=14){c.fillStyle=(i+j+k)%3?m.color+'55':'#ffe3a088';c.fillRect(x+k,j,5,8);}}
 else if(m.theme==='ice'||m.theme==='void'){poly(c,[[x,0],[x+40,h],[x+83,0]],m.color+'38','#10152b88');}
 else {line(c,x+25,0,x+25,h,'#211b32',9);for(let j=0;j<5;j++)circ(c,x+25+Math.sin(j*2)*25,h*.35+j*7,19,m.color+'55','#18192a44',1);}
 }
 const glow=c.createRadialGradient(300,190,20,300,190,340);glow.addColorStop(0,m.color+'18');glow.addColorStop(1,'#07081977');c.fillStyle=glow;c.fillRect(0,0,600,480);
}
function realmDetails(c,s){
 const m=TD.MAPS[s.map];for(let i=0;i<80;i++){if(s.pathSet.has(i))continue;const x=i%10*60+30,y=Math.floor(i/10)*60+30,n=(i*17+s.map*13)%11;
 c.save();c.translate(x,y);c.globalAlpha=.8;
 if(s.map===24){
  if(n<4){for(const side of [-1,1]){poly(c,[[side*25,15],[side*19,-21],[side*12,-10],[side*14,15]],'#85658b','#453451',1.5);line(c,side*18,-10,side*18,12,'#efc2f3',1.3);}}
  else if(n<7){poly(c,[[-22,14],[-12,-5],[0,-17],[12,-5],[22,14],[0,20]],'#726487','#4c385a',1.6);for(const [dx,dy,col] of [[-7,7,'#e7a7c6'],[7,7,'#a5e1e3'],[0,-4,'#f2d8aa']])circ(c,dx,dy,3,col,'#453451',1);}
  else for(const side of [-1,1])circ(c,side*20,13,3,'#f6c4e5','#9b7a9d',1);
 }else if(s.map===23){
  if(n<4){for(const side of [-1,1]){poly(c,[[side*24,12],[side*20,-16],[side*14,-20],[side*10,12]],'#66648c','#302b4c',1.5);line(c,side*18,-12,side*18,9,'#d6c2fa',1.4);}}
  else if(n<7){poly(c,[[-23,12],[-14,2],[14,2],[23,12],[0,20]],'#6c6489','#3d385b',1);circ(c,0,10,4,'#e6d1ff','#8e7eb0',1.3);}
  else{for(const side of [-1,1])circ(c,side*20,12,3,'#d8c5fc','#9c8ebf',1);}
 }else if(s.map===22){
  if(n<4){for(const side of [-1,1]){line(c,side*18,14,side*18,-12,'#925c83',3);line(c,side*18,-5,side*25,-14,'#c985ab',2);line(c,side*18,1,side*10,-8,'#d59fb7',2);circ(c,side*18,-13,3,'#ffdce9','#805b89',1);}}
  else if(n<7){ellipse(c,0,13,20,6,'#3c304f');circ(c,-15,9,4,'#ffe0eb','#8e6e9b',1.3);circ(c,15,9,4,'#efd1f5','#8e6e9b',1.3);}
  else{poly(c,[[-23,12],[-15,6],[15,6],[23,12],[0,19]],'#715575','#362c49',1);line(c,-15,9,15,9,'#e7acc8',1.6);}
 }else if(s.map===21){
  // Sunken docks and pearls, with clear buildable tile centers.
  if(n<4){for(const side of [-1,1]){poly(c,[[side*24,12],[side*20,-12],[side*12,-17],[side*9,12]],'#305469','#193248',1.4);line(c,side*18,-8,side*18,9,'#8dcfd0',1.5);}}
  else if(n<7){ellipse(c,0,8,22,8,'#254858');for(let j=0;j<4;j++)circ(c,-15+j*10,4+(j%2)*4,3.5,j%2?'#88bace':'#c6f4de','#426d7b',1);}
  else{for(const side of [-1,1]){line(c,side*22,-15,side*22,14,'#315267',4);circ(c,side*22,-16,4,'#7fe3e4','#b5f9e9',1);}line(c,-18,15,18,15,'#5c8d98',2);}
 }else if(s.map===20){
  // Royal garden: low trimmed hedges, stone planters, thorn arches and crown mosaics.
  // Keep the middle of each build tile clear for guardian sprites.
  if(n<3){
   ellipse(c,0,12,23,8,'#182d2a');poly(c,[[-22,9],[-17,-4],[0,-10],[17,-4],[22,9]],'#395c47','#1a392f',1.5);
   for(let j=0;j<5;j++){const xx=-16+j*8;ellipse(c,xx,-4+Math.sin(j*2)*3,7,5,'#709a62','#365c42',1);circ(c,xx,0,2.2,j%2?'#c9e1a1':'#efc590');}
  }else if(n<6){
   poly(c,[[-19,12],[-15,-5],[15,-5],[19,12]],'#897e61','#344b43',1.4);ellipse(c,0,-5,17,6,'#c3be91','#48624d',1.1);
   for(const side of [-1,1]){line(c,side*3,-5,side*11,-16,'#577a50',2);ellipse(c,side*12,-15,8,4,'#9ec57d');circ(c,side*10,-19,3,'#f1e2ac','#a88b61',.7);}
  }else if(n<9){
   for(const side of [-1,1]){line(c,side*21,17,side*18,-10,'#294533',4);line(c,side*18,-10,side*7,-19,'#64885a',3);for(let j=0;j<3;j++)poly(c,[[side*(18-j*4),-4-j*5],[side*(24-j*4),-8-j*5],[side*(18-j*4),-12-j*5]],'#91b36e','#304b38',.7);}
  }else{
   poly(c,[[-20,0],[0,-20],[20,0],[0,20]],'#676e53','#a2af7f',1.5);
   poly(c,[[-10,-7],[-4,-1],[0,-12],[4,-1],[10,-7],[6,9],[-6,9]],'#dfd5a2','#52664e',1.2);line(c,-6,12,6,12,'#d2ec9b',1.5);
  }
 }else if(m.theme==='ice'){for(let j=0;j<3;j++){const a=-17+j*12,h=13+(n+j*7)%20;poly(c,[[a-5,15],[a-7,5],[a,-h],[a+7,5],[a+5,15]],m.color+'88','#253c65',1);line(c,a,-h,a,12,'#e5faff88',1);}}
 else if(m.theme==='moon'){if(n<5){poly(c,[[-24,8],[0,-8],[24,8],[0,22]],'#10182d',m.color,1);line(c,-18,8,0,18,m.color,2);line(c,0,18,18,8,m.color,2);}else{line(c,-19,16,-19,-17,'#15152c',4);circ(c,-19,-17,5,m.color,'#fff8',1);}}
 else if(m.theme==='void'){circ(c,0,0,20,null,m.color+'88',1);for(let j=0;j<5;j++){const a=j*Math.PI*2/5;line(c,Math.cos(a)*20,Math.sin(a)*20,Math.cos(a+2.51)*20,Math.sin(a+2.51)*20,m.color+'77',1);}}
 else if(m.theme==='crimson'){if(n<5){line(c,-20,15,-20,-18,'#802e39',5);line(c,20,15,20,-18,'#802e39',5);line(c,-26,-18,26,-18,'#e77c59',5);line(c,-23,-11,23,-11,'#a34a40',3);}else{ellipse(c,0,10,17,7,'#281a24');poly(c,[[-7,8],[0,-12],[8,8]],'#ffb35b','#773a37',1);}}
 else {line(c,-15,15,-15,-7,'#513b40',4);for(let j=0;j<5;j++)circ(c,-15+Math.cos(j*1.26)*9,-9+Math.sin(j*1.26)*8,7,m.color+'aa','#243a35',1);for(let j=0;j<4;j++)ellipse(c,8+j*4,12-j*3,3,2,m.color);}
 c.restore();}
}
function terrainLayer(s){
 const map=s.map;
 let layer=terrainCache.get(map);
 if(layer)terrainCache.delete(map);
 else layer=drawBase(s);
 if(!layer)return null;
 terrainCache.set(map,layer);
 if(terrainCache.size>TERRAIN_CACHE_LIMIT)terrainCache.delete(terrainCache.keys().next().value);
 return layer;
}
function drawBase(s){
 const cv=document.createElement('canvas');cv.width=600;cv.height=480;const c=cv.getContext('2d'),m=TD.MAPS[s.map];if(!c)return null;
 scenery(c,m);realmDetails(c,s);const bg=imgs['realm-'+s.map];if(bg){c.save();c.globalAlpha=s.map>=20?.30:.22;const z=Math.max(600/bg.width,480/bg.height);c.drawImage(bg,(600-bg.width*z)/2,(480-bg.height*z)/2,bg.width*z,bg.height*z);c.restore();}const grad=c.createLinearGradient(0,0,600,480);if(grad?.addColorStop){grad.addColorStop(0,'#fff1');grad.addColorStop(1,'#0004');c.fillStyle=grad;c.fillRect(0,0,600,480);}
 for(let y=0;y<8;y++)for(let x=0;x<10;x++){const k=y*10+x,cx=x*60+30,cy=y*60+30;
 c.fillStyle=(x+y)%2?'#ffffff08':'#0000000a';c.fillRect(x*60+1,y*60+1,58,58);
 if(!s.pathSet.has(k)){c.strokeStyle='#fff1';c.strokeRect(x*60+1,y*60+1,58,58);ellipse(c,cx,cy+15,22,8,'#07091325');circ(c,cx,cy,17,'#00000009',m.color+'28',1);
 const rand=(x*31+y*17+s.map*11)%7;
 if(s.map<20&&(rand===0||rand===4)){const tx=cx-18,ty=cy-16;line(c,tx,ty+12,tx,ty,'#624950',3);
 for(let i=0;i<3;i++)circ(c,tx+(i-1)*6,ty-3+(i%2)*5,6,m.color+'b0','#10151d55',1);}
 if(s.map!==20&&rand===1){poly(c,[[cx+13,cy+13],[cx+24,cy+12],[cx+18,cy+2]],m.color+'65','#0003',1);}
 }}
 pathDraw(c,s);
 realmLandmark(c,s.path[0],m,false,s);
 realmLandmark(c,s.path.at(-1),m,true,s);
 return cv;
}
const PALETTES={aiko:['#efbec6','#986c91','#384566'],mira:['#95e0f1','#548cab','#243c61'],hana:['#b8ebc8','#668f91','#31505c'],glacier:['#9de9ff','#4785ad','#304268'],exorcist:['#b4e4da','#568e8c','#284c5c'],quill:['#d6caff','#8179b6','#443d6c'],dial:['#b6d8ff','#678db7','#304562'],harp:['#edadd9','#b065a1','#493352'],rift:['#efbc8e','#ab704e','#43344b'],sora:['#a9efbc','#4f9f83','#20474a'],weaver:['#e2bdff','#8665bb','#3b2d54'],phoenix:['#ffc185','#c35a37','#58313c'],tide:['#70dce6','#338d9b','#183948'],blade:['#ffbd72','#c55c48','#352237'],frost:['#78e5ff','#7396d8','#252640'],spirit:['#fc83cb','#b261ad','#3a2548'],nova:['#bda4ff','#7968b4','#30264c'],thunder:['#ffe567','#bc9857','#342a42'],flame:['#ff8265','#ce5348','#40202e'],akira:['#ff9b6b','#bc483f','#2d2032'],yuki:['#7adfff','#8ea9e2','#23374f'],ren:['#ffe27a','#ddaa4a','#372e47']};
function mangaUnit(c,key,x,y,r,level,t,hero=false,attack=0,angle=0){
 const reduced=motionReduced();
 const motion=reduced?0:attack;
 const sp=PALETTES[key]||['#caa4ea','#7d5a96','#39273e'],bob=reduced?0:Math.sin(t*4+x*.06)*(hero?2:1),scale=r/23;
 c.save();c.translate(x+Math.cos(angle)*motion*8,y+bob+Math.sin(angle)*motion*8);c.scale(scale*(1+motion*.12),scale*(1-motion*.08));
 ellipse(c,0,19,22,7,'#08081380');ellipse(c,0,13,20,7,'#202038',sp[0]+'99',2);
 const heroRow=hero?HERO_LIST.indexOf(key):-1;
 if(heroAtlas&&heroRow>=0){
  const pose=reduced?(attack>0?3:0):attack>.92?2:attack>0?3:Math.floor(t*2)%2;
  if(level>=3){
   for(const side of [-1,1])poly(c,[[side*8,-3],[side*17,-8],[side*21,2],[side*14,4]],sp[1],sp[0],1.4);
  }
  if(level>=5)circ(c,0,-5,25,null,sp[0]+'9a',2);
  c.save();c.scale(Math.cos(angle)<-.15?-1:1,1);
  c.drawImage(heroAtlas,pose*64,heroRow*64,64,64,-27,-28,54,54);
  c.restore();
 }
 else if(guardianAtlas&&!hero&&GUARDIAN_ROWS.includes(key)){
  const row=GUARDIAN_ROWS.indexOf(key),pose=attack>0?(reduced||attack<.8?2:1):0;
  if(level>=3){
   for(const side of [-1,1])poly(c,[[side*10,5],[side*20,6],[side*22,14],[side*13,17]],sp[1],sp[0],1.3);
  }
  if(level>=5)circ(c,0,-1,25,null,sp[0]+'99',2);
  c.save();c.scale(Math.cos(angle)<-.15?-1:1,1);
  c.drawImage(guardianAtlas,pose*64,row*64,64,64,-28,-26,56,56);
  c.restore();
 }
 else if(imgs[key]){circ(c,0,-2,21,'#181626',sp[0]);c.save();c.beginPath();c.arc(0,-2,19,0,Math.PI*2);c.clip();c.drawImage(imgs[key],-20,-22,40,40);c.restore();}
 else {
 // Hand-drawn chibi silhouettes with distinct equipment, cloak, anime eyes and ink outlines.
 poly(c,[[-11,0],[-19,16],[-8,14],[0,19],[10,14],[18,16],[11,0]],sp[1],'#171322');
 line(c,-6,6,-8,17,'#221a34',5);line(c,6,6,8,17,'#221a34',5);
 poly(c,[[-10,-3],[10,-3],[13,9],[0,14],[-13,9]],sp[2],'#181221');poly(c,[[-9,-3],[0,3],[9,-3],[0,11]],sp[0],'#221b32',1);
 if(level>=3){for(const side of [-1,1]){poly(c,[[side*5,-3],[side*17,-7],[side*20,2],[side*9,5]],sp[0],sp[2],1);line(c,side*9,7,side*13,13,'#ffe6a1',2);}}if(level>=5){circ(c,0,-8,25,null,sp[0]+'99',2);for(let j=0;j<4;j++){const a=t*2+j*1.57;circ(c,Math.cos(a)*26,Math.sin(a)*26,2.5,sp[0]);}}const skin='#ffe0c4';ellipse(c,0,-13,12,13,skin,'#221a31');
 poly(c,[[-13,-13],[-15,-22],[-7,-27],[-3,-24],[3,-28],[10,-24],[15,-19],[12,-10],[5,-17],[1,-10],[-5,-18],[-11,-9]],sp[0],'#292038');
 ellipse(c,-5,-12,2.8,3.4,'#34243e');ellipse(c,5,-12,2.8,3.4,'#34243e');circ(c,-6,-13,1,'#fff');circ(c,4,-13,1,'#fff');line(c,-2,-5,2,-5,'#a85b6a',1);
 if(key==='blade'||key==='akira'){line(c,10,5,25,-21,'#271a37',6);line(c,11,4,25,-21,'#f4f8ff',3);line(c,8,2,16,6,sp[0],4);}
 else if(key==='spirit'||key==='ren'){c.beginPath();c.arc(12,-2,14,-Math.PI*.6,Math.PI*.6);c.strokeStyle=sp[0];c.lineWidth=3;c.stroke();line(c,8,-15,8,11,'#eee9d7',1);line(c,5,-2,26,-2,sp[0],2);}
 else {line(c,12,12,20,-17,'#241b34',4);circ(c,20,-18,7,sp[0]+'90',sp[0],2);circ(c,20,-18,3,'#fff');}
 }
 if(attack>0){c.save();c.rotate(angle);c.globalAlpha=attack;line(c,8,0,34,0,sp[0],3);circ(c,30,0,4,'#fff',sp[0]);c.restore();}
 if(hero){circ(c,0,0,27,null,sp[0],2);label(c,'H',0,25,'#fff3d8',10);}
 else {for(let i=0;i<Math.min(level,5);i++)circ(c,(i-(Math.min(level,5)-1)/2)*6,25,2.4,level>=4?'#ffb6f0':'#ffe19c');}
 c.restore();
}
const ENEMY_MARKS=[
 ['✦','Dragon ember','#ffb984',e=>e.dragonEmber>0],
 ['▲','Burning','#ffc08b',e=>e.burn>0&&!(e.dragonEmber>0)],
 ['◇','Frost sigil','#b5eeff',e=>e.freeze>0&&e.frostSigil],
 ['✚','Frozen','#b5eeff',e=>e.freeze>0&&!e.frostSigil],
 ['≋','Slowed','#9edcfb',e=>e.slow>0&&!(e.freeze>0)],
 ['ϟ','Storm mark','#ffe59b',e=>e.stormMark>0],
 ['⊘','Ward silenced','#94ffdf',e=>e.wardMuted>0],
 ['»','Ash Hound sprint','#ffad65',TD.houndSurging],
 ['☍','Binding aura · guardian attacks slowed','#d0b0ff',TD.binding],
 ['☀','Solar surge · +45% escort movement','#ffd49b',e=>e.solarHaste>0],
 ['➶','Mist Courier haste · +25% movement','#8cf1e7',e=>e.courierHaste>0],
 ['⊘','Seal Monk · support ability silenced','#b4e4da',TD.sealMuted],
 ['◇','Rime breath · −25% normal damage until burning','#b9deff',TD.dragonFrosted],
 ['❄','Rime armor · −35% normal damage while chilled not burning','#c0e8ff',TD.rimeGuarded],
 ['⬢','Lattice formation · −25% normal damage','#92e8c8',(e,s)=>TD.latticeGuarded(s,e)],
 ['⬙','Harbinger link · break this shield','#e4a8eb',TD.glassLinked],
 ['⟡','Obsidian mark · shield repair blocked','#e7a3d9',TD.repairBlocked],
 ['◒','Lunar shroud · hero and area still hit','#cbd7ff',TD.lunarVeiled],
 ['☽','Moon Beacon · veil revealed','#cbd7ff',e=>e.phaseRevealed>0],
 ['❈','Briar crown link · freeze or silence this Herald','#d2ec9b',TD.briarLinked],
 ['✽','Dawn Purifier · burn and slow cleansed','#a9e5d9',TD.purifierPulsing],
 ['◐','Phase veil · hero and splash still hit','#c6adff',TD.phaseVeiled],
 ['♜','Bastion Ram · 4 shrine damage while shielded','#f4c987',e=>e.type==='ram'&&e.shield>0],
 ['✙','Glass Mender · allied shields repaired','#a9e4bc',TD.glassPulsing],
 ['⊗','Null Scribe · allied marks cleansed','#b7c7f7',TD.nullPulsing],
 ['▧','Ink veil · two normal hero attacks to remove','#b8b1fa',TD.inkVeiled],
 ['⌛','Hourglass wind-up','#ffe6a6',TD.hourglassCharging],
 ['»','Hourglass dash · +65% movement','#ffe6a6',TD.hourglassSurging],
 ['➤','Thorn Charger shell sprint · +60% movement','#b9e79a',TD.thornSurging],
 ['✎','Quill mark · next normal hero attack +40%','#d6caff',TD.scribeMarked],
 ['♫','Harmony mark · next different guardian hit +30%','#edadd9',TD.harpMarked],
 ['⚙','Adaptive plating · repeated guardian damage −35%','#f0c38e',TD.cogGuarded],
 ['⚓','Anchored · knockback blocked','#9bdadf',TD.anchored],
 ['⌁','Rune Leech · hero recovery reduced','#b4a7ef',TD.leechActive],
 ['☙','Moon Etcher mark · next hero skill +25%','#e6c3ff',TD.etcherMarked],
 ['◇','Opal Ward · first skill damage −60%','#b7d7f7',TD.opalWarded],
 ['◒','Lantern Devourer · Beacon Weave dispelled','#edb6ef',TD.devourerPulsing],
 ['♫','Coral Siren · attack range −25%','#f6a9bf',TD.sirenActive],
 ['↝','Undertow Eel · move recovery 65%','#83cff1',TD.undertowActive],
 ['✣','Astral veil · −30% normal damage','#d7c3ff',(e,s)=>TD.mothVeiled(s,e)],
 ['⬟','Heatproof shell · blocks burn damage','#ff9e68',e=>e.type==='cinder'&&e.shield>0],
 ['↻','Shield recharging','#91e9af',TD.shellRecharging],
 ['↶','Push resistant','#aef0ce',e=>e.pushGuard>0]
];
function drawEnemyMarks(c,e,x,y,r,s){
 const marks=ENEMY_MARKS.filter(([, , ,active])=>active(e,s));
 if(!marks.length)return;
 const width=marks.length*19,left=Math.max(3,Math.min(597-width,x-width/2)),cy=Math.max(10,y-r-25);
 marks.forEach(([symbol,,color],i)=>{
  const cx=left+i*19+9;
  circ(c,cx,cy,8,'#181528',color,1.3);
  label(c,symbol,cx,cy,color,13);
 });
}
function enemyMarkLegend(){
 return '<details class="td-enemy-legend"><summary>Enemy status symbols</summary><div>'+ENEMY_MARKS.map(([symbol,name,color])=>
  '<span><b style="color:'+color+'" aria-hidden="true">'+symbol+'</b> '+name+'</span>').join('')+
  '<span><b class="td-legend-shield" aria-hidden="true">━</b> Shield bar</span></div></details>';
}
function enemyUnit(c,e,p,time,direction,s){
 const b=TD.ENEMIES[e.type],big=TD.isBoss(e.type),r=big?30:e.type==='titan'?26:e.type==='splinter'?11:['armor','shield','warden','husk','scarab','binder','cinder','anchor','cog','lattice','rime','thorncharger'].includes(e.type)?20:15,scale=r/20;
 const reduced=motionReduced();
 const x=p.x*60,y=p.y*60+(reduced?0:Math.sin(time*9+e.id)*1.6),ink='#160f28',col=e.freeze>0?'#91e9ff':e.flash>0?'#fff3da':b.color;
 c.save();c.translate(x,y);ellipse(c,0,14*scale,18*scale,6*scale,'#06091570');
 const bossPhase=big&&[1,2].includes(e.phase)?e.phase:0;
 const spriteKey=e.type==='prismoracle'?(e.oracleCharge>0?'prismoracle-charge':'prismoracle'):e.type==='sphinx'?(e.sphinxCharge>0?'sphinx-charge':'sphinx'):e.type==='reefking'?(e.reefCharge>0?'reefking-charge':'reefking'):e.type==='leviathan'?(e.abyssCharge>0?'leviathan-charge':'leviathan'):e.type==='briarqueen'?(e.briarCharge>0?'briarqueen-charge':'briarqueen'):e.type==='lunar'?(TD.lunarVeiled(e)?'lunar-veiled':e.lunarCharge>0?'lunar-charge':'lunar'):e.type==='stalker'?(TD.phaseVeiled(e)?'stalker-veiled':'stalker'):e.type==='solar'?(e.solarCharge>0?'solar-charge':'solar'):e.type==='glassharbinger'?(e.glassCharge>0?'glassharbinger-charge':'glassharbinger'):e.type==='rimedragon'?(e.dragonCharge>0?'rimedragon-charge':'rimedragon'):e.type==='monarch'?(e.crystalCharge>0?'monarch-ward':'monarch'):e.type==='archivist'?(e.studyCharge>0?'archivist-seal':'archivist'):e.type==='chronarch'?(e.timeCharge>0?'chronarch-charging':'chronarch'):e.type==='matriarch'?(e.astralCharge>0?'matriarch-constellation':'matriarch'):e.type==='regent'?(e.mistCharge>0?'regent-veil':'regent'):e.type==='empress'?(e.mirrorAwakened?'empress-awakened':'empress'):e.type==='sovereign'?(e.jadeCharge>0?'sovereign-ritual':'sovereign'):e.type==='tempest'?(e.tempestCharge>0||e.tempestDash>0?'tempest-charged':'tempest'):big?['boss','boss-enraged','boss-eclipse'][bossPhase]:e.type;
 const spriteRow=SPRITE_ROWS.indexOf(spriteKey);
 if(enemyAtlas&&spriteRow>=0){
  const flying=['phantom','swift','wraith','boss','splinter','empress','reflection','tempest','courier','regent','moth','matriarch','leech','hourglass','ink'].includes(e.type);
  const animation=flying?time*(big?6+bossPhase*2:11):e.progress*20;
  const frame=e.freeze>0||reduced?0:(Math.floor(animation)+e.id)%6;
  const size=52*scale;
  if(big){
   const aura=e.type==='prismoracle'?'#e5b8f3':e.type==='sphinx'?'#cbbbf8':e.type==='reefking'?'#ffb9d6':e.type==='leviathan'?'#7fe3e4':e.type==='briarqueen'?'#d2ec9b':e.type==='lunar'?'#cbd7ff':e.type==='solar'?'#ffd49b':e.type==='glassharbinger'?'#e4a8eb':e.type==='rimedragon'?'#b9deff':e.type==='monarch'?'#a9fff1':e.type==='archivist'?'#cfd4ff':e.type==='chronarch'?'#ffd191':e.type==='matriarch'?'#d9b7ff':e.type==='regent'?'#b9e1ed':e.type==='sovereign'?'#d7ed9d':e.type==='tempest'?'#a2f5d0':e.type==='empress'?'#aaf5ff':['#a25edb','#ff597d','#e0aaff'][bossPhase];
   const radius=29+(reduced?0:Math.sin(time*5)*2);
   circ(c,0,0,radius,null,aura,2);
   if(e.type==='leviathan'&&e.abyssCharge>0){c.save();c.setLineDash([6,5]);circ(c,0,0,2.6*60,null,'#7fe3e4aa',2);c.restore();}
   if(bossPhase>0){
    for(let i=0,n=bossPhase===1?4:6;i<n;i++){
     const a=i*Math.PI*2/n+(reduced?0:time*(bossPhase===1?-.8:.55));
     const px=Math.cos(a)*radius,py=Math.sin(a)*radius;
     poly(c,[[px,py-4],[px+3,py],[px,py+4],[px-3,py]],aura,'#221730',1);
    }
   }
  }
  c.save();c.scale(direction,1);c.drawImage(enemyAtlas,frame*64,spriteRow*64,64,64,-size/2,-size*.61,size,size);c.restore();
  c.scale(scale,scale);
  if(e.flash>0)circ(c,0,-2,3,'#fff3da');
 }else{
const stride=e.freeze>0||reduced?0:Math.sin(time*12+e.id);c.scale(scale*(1+stride*.055),scale*(1-stride*.08));if(!['phantom','swift','wraith','splinter'].includes(e.type)){for(const side of [-1,1]){const foot=side*stride*5;line(c,side*7,8,side*9+foot,18,'#20152d',6);ellipse(c,side*9+foot,18,5,3,b.color,ink,1);}}else{for(let j=0;j<3;j++)ellipse(c,Math.sin(time*5+j)*8,17+j*4,5-j,2,b.color+'55');}
 if(imgs[e.type]){circ(c,0,0,17,'#171126',col);c.save();c.beginPath();c.arc(0,0,15,0,Math.PI*2);c.clip();c.drawImage(imgs[e.type],-16,-16,32,32);c.restore();}
 else {
 if(e.type==='empress'){circ(c,0,0,28,null,'#aaf5ff',2);poly(c,[[-24,20],[-15,-8],[-20,-25],[-5,-16],[0,-28],[5,-16],[20,-25],[15,-8],[24,20],[0,26]],'#4c486f','#aaf5ff',2);poly(c,[[-8,0],[0,-7],[8,0],[0,14]],'#c9ffff','#454462',2);}
 else if(e.type==='reflection'){poly(c,[[-10,-22],[10,-22],[16,-6],[11,16],[0,22],[-11,16],[-16,-6]],'#597ca1','#c9ffff',2);poly(c,[[-7,-15],[6,-15],[9,-7],[-5,10]],'#d4ffff');}
 else if(big){const aura=e.phase===2?'#e0aaff':e.phase===1?'#ff597d':'#a25edb';circ(c,0,0,28+(reduced?0:Math.sin(time*5)*3),null,aura,2);poly(c,[[-25,17],[-23,-13],[-10,-24],[0,-17],[10,-24],[23,-13],[25,17],[0,26]],'#29142f',aura,2);for(const side of [-1,1]){poly(c,[[side*8,-10],[side*29,-25],[side*24,5],[side*12,16]],'#6d326d',aura,1);line(c,side*16,8,side*23,20,'#ffb6e4',3);}circ(c,0,10,6,aura,'#fff',1);}
 else if(e.type==='shield'){poly(c,[[-18,-18],[18,-18],[21,3],[0,24],[-21,3]],'#416c70',ink,2);poly(c,[[0,-15],[14,-8],[12,9],[0,18],[-12,9],[-14,-8]],'#9debd4','#d5fff1',2);line(c,0,-13,0,14,'#376e77',3);}
 else if(e.type==='scarab'){ellipse(c,0,0,18,22,'#27564b','#91e9af',2);line(c,0,-20,0,20,'#beecc8',3);for(const side of [-1,1])for(let i=0;i<3;i++)line(c,side*13,-10+i*10,side*24,-15+i*15,'#91e9af',3);}
 else if(e.type==='husk'){poly(c,[[0,-25],[18,-15],[21,10],[0,23],[-21,10],[-18,-15]],'#744278','#fa9ee3',2);poly(c,[[0,-21],[-5,-5],[3,4],[-3,13],[0,22]],null,'#ffd0ee',2);}
 else if(e.type==='splinter'){poly(c,[[0,-23],[16,-3],[2,20],[-14,1]],'#b2629e','#ffe0f4',2);}
 else if(e.type==='warden'){poly(c,[[0,-25],[19,-7],[12,17],[-12,17],[-19,-7]],'#77503d','#ffc872',2);circ(c,0,11,7,'#ffdc91','#ffecca',2);}
 else if(e.type==='healer'){poly(c,[[-17,16],[-12,-12],[0,-24],[12,-12],[17,16]],'#375d43',ink,2);line(c,18,18,18,-22,'#b5e8a0',3);circ(c,18,-23,5,'#eaffb4');}
 else if(e.type==='phantom'){c.globalAlpha=.75+.2*Math.sin(time*5+e.id);poly(c,[[-20,8],[-12,-15],[0,-23],[12,-15],[20,8],[7,3],[0,20],[-7,3]],b.color,ink);c.globalAlpha=1;}
 else if(e.type==='titan'){poly(c,[[-23,-12],[-14,-23],[14,-23],[23,-12],[18,18],[-18,18]],b.color,ink,3);line(c,-20,-6,20,-6,'#fff2c2',3);}
 else if(e.type==='swift'||e.type==='wraith'){poly(c,[[-18,-3],[-6,-16],[0,-12],[8,-16],[18,-3],[10,8],[0,15],[-10,8]],b.color+'a6',ink);}
 else{poly(c,[[-15,-1],[-12,-17],[0,-21],[12,-17],[15,-1],[10,13],[0,18],[-10,13]],'#2d2041',ink,2.5);poly(c,[[-13,1],[-6,-5],[0,2],[6,-5],[13,1],[11,11],[0,15],[-11,11]],b.color,ink,1.5);}
 if(big||e.type==='armor'){poly(c,[[-12,-13],[-22,-27],[-5,-18]],col,ink);poly(c,[[12,-13],[22,-27],[5,-18]],col,ink);}
 ellipse(c,0,-7,11,10,e.flash>0?'#fff1cf':'#3b2b53',ink);poly(c,[[-9,-10],[-2,-7],[-3,-4],[-9,-6]],col);poly(c,[[9,-10],[2,-7],[3,-4],[9,-6]],col);
 if(e.type==='healer'){circ(c,16,-15,7,'#234632','#a4f89a');label(c,'+',16,-15,'#baf6a1',12);}
 }
 }
 if(e.shield>0)circ(c,0,-1,23,null,'#91f5d6',2);if(e.freeze>0)circ(c,0,0,22,'#81dcff28','#86e8ff',1);if(e.burn>0){for(let i=0;i<3;i++)poly(c,[[-10+i*10,15],[-13+i*10,4],[-4+i*10,13]],'#ffae6d');}
 c.restore();const bar=r*2;c.fillStyle='#1b1126';c.fillRect(x-r,y-r-10,bar,5);c.fillStyle=e.hp>e.maxHp*.4?'#85f0a6':'#ff6a8c';c.fillRect(x-r,y-r-10,bar*Math.max(0,e.hp/e.maxHp),5);
 if(e.shield>0){c.fillStyle='#88f3dc';c.fillRect(x-r,y-r-13,bar*Math.min(1,e.shield/Math.max(1,e.maxShield)),2);}
 drawEnemyMarks(c,e,x,y,r,s);
}
function defeatFx(c,x,y,f,reduced){
 const q=Math.max(0,Math.min(1,1-f.ttl/f.duration)),fade=1-q,color=f.color;
 if(reduced){c.globalAlpha=fade*.55;circ(c,x,y,9,null,color,2);return;}
 c.globalAlpha=fade;
 if(f.style==='mist'){
  for(let i=0;i<5;i++){
   const xx=x+Math.sin(i*1.9+f.seed+q*3)*(7+q*10);
   c.globalAlpha=fade*(.26+i*.08);ellipse(c,xx,y-q*(14+i*4),3+q*10,2+q*5,color);
  }
  return;
 }
 if(f.style==='runes'){
  circ(c,x,y,6+q*25,null,color,1.5);
  for(let i=0;i<5;i++){
   const a=i*Math.PI*2/5+q;
   label(c,'✦',x+Math.cos(a)*(6+q*25),y+Math.sin(a)*(6+q*25)-q*12,color,10);
  }
  return;
 }
 const eclipse=f.style==='eclipse',ice=f.style==='ice',shards=ice||f.style==='shards';
 if(eclipse){circ(c,x,y,16+q*41,null,'#dfbdff',2.5);circ(c,x,y,5+q*33,'#130e2c66',color,2);}
 for(let i=0,n=eclipse?12:shards?8:5;i<n;i++){
  const angle=i*Math.PI*2/n+(f.seed||0)*.73;
  const r=4+q*((eclipse?40:shards?25:13)+i%3*4);
  const px=x+Math.cos(angle)*r,py=y+Math.sin(angle)*r+(shards?q*q*13:-q*8);
  if(shards||eclipse){
   c.save();c.translate(px,py);c.rotate(angle+q*2);
   poly(c,[[-2,2],[0,-5],[3,1],[0,4]],color,ice?'#f0ffff':'#22203b',1);
   c.restore();
  }else circ(c,px,py,1.5+fade,color);
 }
}
function draw(g){
 if(!context)return;const c=context,s=g.td,m=TD.MAPS[s.map],calm=motionReduced();if(!base)base=terrainLayer(s);if(!base)return;c.clearRect(0,0,600,480);c.drawImage(base,0,0);
 const t=TD.towerAt(s,g.tdCell);if(t){const p=TD.xy(t.cell),color=TD.TOWERS[t.type].color;circ(c,p.x*60,p.y*60,TD.stats(t,s).range*60,color+'13',color+'a0',2);}
 if(t&&TD.buildTerrainAt(s,t.cell)?.heroDamage){
  const p=TD.xy(t.cell),terrain=TD.buildTerrainAt(s,t.cell),active=TD.relayActive(s,t.cell);
  c.save();c.setLineDash([4,4]);circ(c,p.x*60,p.y*60,terrain.heroRadius*60,null,active?'#ffd191':'#a994aa',1.7);
  if(active){const h=TD.xy(s.hero.cell);line(c,p.x*60,p.y*60,h.x*60,h.y*60,'#ffd191',1.8);}
  c.restore();
 }
 if(t?.type==='beacon'){const p=TD.xy(t.cell);c.save();c.setLineDash([4,4]);circ(c,p.x*60,p.y*60,TD.TOWERS.beacon.revealRadius*60,null,TD.TOWERS.beacon.color,2);c.restore();}
 if(t?.type==='warder'){
  const p=TD.xy(t.cell),col=t.timeLock>0?'#998b9b':TD.TOWERS.warder.color; c.save();c.setLineDash([4,4]);circ(c,p.x*60,p.y*60,TD.TOWERS.warder.warderRadius*60,null,col,1.8);
  if(!(t.timeLock>0))for(const u of s.towers){const q=TD.xy(u.cell);if(u!==t&&Math.hypot(p.x-q.x,p.y-q.y)<=TD.TOWERS.warder.warderRadius)line(c,p.x*60,p.y*60,q.x*60,q.y*60,col,2);}
  c.restore();
 }
 if(t?.type==='sun'){
  const p=TD.xy(t.cell),x=p.x*60,y=p.y*60,color=TD.TOWERS.sun.color;
  c.save();c.setLineDash([4,4]);circ(c,x,y,TD.TOWERS.sun.auraRadius*60,null,color,1.8);
  for(const u of s.towers){const q=TD.xy(u.cell);if(u.type!=='sun'&&Math.hypot(p.x-q.x,p.y-q.y)<=TD.TOWERS.sun.auraRadius)line(c,x,y,q.x*60,q.y*60,color,2);}
  c.restore();
 }
 const preview=currentPlan(g);
 if(preview){
  const {origin,range,covered}=preview,color=TD.TOWERS[g.tdType].color,px=origin.x*60,py=origin.y*60;
  c.save();c.setLineDash([5,4]);circ(c,px,py,range*60,color+'19',color,2);c.setLineDash([]);
  if(preview.revealTiles){c.setLineDash([4,4]);circ(c,px,py,preview.revealRadius*60,null,'#e5efff',2);c.setLineDash([]);for(const [x,y] of preview.newRevealTiles)circ(c,x*60+30,y*60+30,7,null,'#e5efff',2);}
  if(preview.anchorAura){
   const q=TD.xy(preview.anchorAura.cell),col=preview.anchorAura.already?'#a99b90':color;
   c.setLineDash([4,4]);circ(c,px,py,preview.anchorAura.radius*60,null,color,1.8);
   if(preview.anchorAura.inRange){line(c,px,py,q.x*60,q.y*60,col,2);circ(c,q.x*60,q.y*60,25,null,col,1.5);}
   c.setLineDash([]);
  }
  if(preview.heroAura){
   const q=TD.xy(preview.heroAura.cell),col=preview.heroAura.already?'#a99b90':color;
   c.setLineDash([4,4]);circ(c,px,py,TD.TOWERS.weaver.heroAuraRadius*60,null,color,1.8);
   if(preview.heroAura.inRange){line(c,px,py,q.x*60,q.y*60,col,2);circ(c,q.x*60,q.y*60,25,null,col,1.5);}
   c.setLineDash([]);
  }
  if(preview.pearlAura){
   c.setLineDash([4,4]);circ(c,px,py,preview.pearlRadius*60,null,color,1.8);
   for(const a of preview.pearlAura){const q=TD.xy(a.cell),col=a.already?'#a99b90':color;line(c,px,py,q.x*60,q.y*60,col,2);circ(c,q.x*60,q.y*60,24,null,col,1.5);}
  }
  if(preview.wardAura){
   c.setLineDash([4,4]);circ(c,px,py,preview.warderRadius*60,null,color,1.8);
   for(const a of preview.wardAura){const q=TD.xy(a.cell),col=a.already?'#a99b90':color;line(c,px,py,q.x*60,q.y*60,col,2);circ(c,q.x*60,q.y*60,24,null,col,1.5);}
   c.setLineDash([]);
  }
  if(preview.aura){
   c.setLineDash([4,4]);circ(c,px,py,TD.TOWERS.sun.auraRadius*60,null,color,1.8);
   for(const a of preview.aura){const q=TD.xy(a.cell),col=a.already?'#a99b90':color;line(c,px,py,q.x*60,q.y*60,col,2);circ(c,q.x*60,q.y*60,24,null,col,1.5);}
   c.setLineDash([]);
  }
  for(const [x,y] of covered)circ(c,x*60+30,y*60+30,5,'#fff6d3',color,2);
  for(const [x,y] of preview.markOverlapTiles||[])circ(c,x*60+30,y*60+30,8,null,'#efb5ff',2.5);
  c.globalAlpha=.65;mangaUnit(c,g.tdType,px,py,23,1,0);c.restore();
 }
 if(g.tdMode==='move'){for(const [x,y] of s.path)circ(c,x*60+30,y*60+30,5,m.color+'b0');}
 if(g.tdMode==='skill'){
  const areas=TD.heroSkillArea(s);
  if(areas){
   const support=TD.hanaSupportArea(s)||TD.aikoSupportArea(s),best=Math.max(...areas.map((n,i)=>n+(support?.[i]||0))),color=TD.HEROES[s.hero.type].color;
   for(let i=0;i<areas.length;i++){
    const count=areas[i],supported=support?.[i]||0,top=count+supported===best;if(!count)continue;
    const {x,y}=TD.xy(i),px=x*60,py=y*60;
    c.fillStyle=color+(top?'44':'1e');c.fillRect(px-26,py-26,52,52);
    c.strokeStyle=color+(top?'ee':'55');c.lineWidth=top?2:1;c.strokeRect(px-26,py-26,52,52);
    if(top||supported){circ(c,px+17,py-17,8,'#161426',color,1);label(c,String(count),px+17,py-17,'#fff6df',10);}if(supported){circ(c,px-17,py-17,8,'#161426','#ffe3a5',1);label(c,'+'+supported,px-17,py-17,'#ffe3a5',9);}
   }
  }
 }
 let heroAttack=null;
 const attacks=new Map();for(const f of s.effects){
 if(f.actor===s.hero?.type&&f.kind==='heroSkill')heroAttack={power:Math.min(1,f.ttl*3),angle:0};
 if(!f.from||!f.to)continue;const k=Math.floor(f.from.y)*TD.COLS+Math.floor(f.from.x);const attack={power:Math.min(1,f.ttl*5),angle:Math.atan2(f.to.y-f.from.y,f.to.x-f.from.x)};
 if(f.kind==='hero'){if(!heroAttack||heroAttack.power<=attack.power)heroAttack=attack;}
 else attacks.set(k,attack);}
 for(const unit of s.towers){const p=TD.xy(unit.cell),a=attacks.get(unit.cell);mangaUnit(c,unit.type,p.x*60,p.y*60,23,unit.level,visualTime,false,a?.power||0,a?.angle||0);if(unit.type==='moon'&&unit.focusHits){for(let i=0;i<unit.focusHits;i++)circ(c,p.x*60-4+i*8,p.y*60-24,3,'#c6b5ff','#241c42',1);}if(TD.auraSource(s,unit)){circ(c,p.x*60+19,p.y*60-18,8,'#251c22','#ffe196');label(c,'☀',p.x*60+19,p.y*60-18,'#ffe196',12);}if(TD.relayActive(s,unit.cell)){circ(c,p.x*60+19,p.y*60+19,8,'#33243b','#ffd191');label(c,'⚙',p.x*60+19,p.y*60+19,'#ffd191',12);}if(unit.timeLock>0){circ(c,p.x*60,p.y*60,25,null,'#ffd191',2);circ(c,p.x*60-19,p.y*60-18,8,'#251c32','#ffd191');label(c,'⌛',p.x*60-19,p.y*60-18,'#ffd191',12);}}
 for(const unit of s.towers){const pearl=TD.pearlSource(s,unit);if(!pearl)continue;const p=TD.xy(unit.cell),q=TD.xy(pearl.cell);c.save();c.setLineDash([3,5]);line(c,p.x*60,p.y*60,q.x*60,q.y*60,'#ffe0eb99',1.5);c.restore();}
 if(s.enemies.some(TD.sirenActive)){
  c.save();c.setLineDash([4,5]);for(const e of s.enemies.filter(TD.sirenActive)){const p=TD.point(s,e);circ(c,p.x*60,p.y*60,TD.SIREN_RADIUS*60,null,'#f6a9bf99',1.8);}
  for(const unit of s.towers){const enemy=TD.sirenSource(s,unit);if(!enemy)continue;const p=TD.xy(unit.cell),q=TD.point(s,enemy);line(c,p.x*60,p.y*60,q.x*60,q.y*60,'#f6a9bf',1.4);}
  c.restore();
 }
 if(s.enemies.some(TD.binding)){
  c.save();c.setLineDash([3,4]);
  for(const unit of s.towers){const source=TD.binderSource(s,unit);if(!source)continue;
   const p=TD.xy(unit.cell),q=TD.point(s,source);
   line(c,q.x*60,q.y*60,p.x*60,p.y*60,'#d0b0ff',1.7);
   circ(c,p.x*60-19,p.y*60-18,8,'#251c32','#d0b0ff');label(c,'☍',p.x*60-19,p.y*60-18,'#d0b0ff',12);
  }
  c.restore();
 }
 if(s.hero){
  const p=TD.xy(s.hero.cell),aim=s.hero.aim;
  const facing=aim?Math.atan2(aim.y-p.y,aim.x-p.x):0;
  const anchor=TD.heroAnchorSource(s);
  if(anchor){const q=TD.xy(anchor.cell);c.save();c.setLineDash([5,4]);line(c,p.x*60,p.y*60,q.x*60,q.y*60,'#a7e1df',2);circ(c,q.x*60,q.y*60,TD.TOWERS.tidelantern.anchorRadius*60,null,'#a7e1df66',1.5);c.restore();}
  const weaver=TD.heroWeaverSource(s);
  if(weaver){const q=TD.xy(weaver.cell);c.save();c.setLineDash([4,4]);line(c,p.x*60,p.y*60,q.x*60,q.y*60,'#e2bdff',2);circ(c,q.x*60,q.y*60,TD.TOWERS.weaver.heroAuraRadius*60,null,'#e2bdff66',1.5);c.restore();}
  mangaUnit(c,s.hero.type,p.x*60,p.y*60-4,26,s.hero.level,visualTime,true,heroAttack?.power||0,heroAttack?.angle??facing);
 }
 if(s.echoes?.length){
  c.save();c.setLineDash([5,5]);
  for(const {to,radius,color} of s.echoes){
   const x=to.x*60,y=to.y*60;
   circ(c,x,y,radius*60,color+'21',color,2);
   label(c,'♧',x,y-8,color,16);
  }
  c.restore();
 }
 const visible=s.enemies.map(e=>({e,p:TD.point(s,e)})).sort((a,b)=>a.p.y-b.p.y);
 if(visible.some(({e})=>e.type==='warden')){
  c.save();c.setLineDash([5,4]);
  for(const {e,p} of visible){
   const source=TD.wardSource(s,e,p);if(!source)continue;
   const a=TD.point(s,source);
   line(c,a.x*60,a.y*60,p.x*60,p.y*60,'#ffc872b0',2);
   circ(c,p.x*60,p.y*60,14,null,'#ffdf9c',2);
  }
  c.restore();
 }
 if(visible.some(({e})=>e.type==='empress')){
  c.save();c.setLineDash([8,3,2,3]);
  for(const {e,p} of visible)if(e.type==='empress')for(const guard of TD.mirrorGuards(s,e)){
   const a=TD.point(s,guard);line(c,p.x*60,p.y*60,a.x*60,a.y*60,'#aaf5ff',2);
  }
  c.restore();
 }
 for(const {e,p} of visible){
  const i=Math.max(0,Math.min(s.path.length-2,Math.floor(e.progress))), a=s.path[i],b=s.path[i+1];
  enemyUnit(c,e,p,visualTime,b[0]<a[0]?-1:1,s);
 }
 for(const f of s.effects){const a=f.from,b=f.to,x=b.x*60,y=b.y*60;c.save();c.globalAlpha=Math.min(1,f.ttl*5);
 if(f.kind==='defeat'){defeatFx(c,x,y,f,calm);c.restore();continue;}
 if(f.kind==='courierPulse'){circ(c,x,y,f.radius*60,null,f.color,2);label(c,'➶',x,y-17,f.color,18);c.restore();continue;}
 if(f.kind==='galePush'){circ(c,x,y,18,null,f.color,2);label(c,'↶',x,y-17,f.color,18);c.restore();continue;}
 if(f.kind==='number'){label(c,String(f.amount),x,y-22-(calm?0:(.5-f.ttl)*33),f.color,15);c.restore();continue;}
 if(calm){
  if(a)line(c,a.x*60,a.y*60,x,y,f.color+'66',2);
  if(f.radius)circ(c,x,y,f.radius*60,null,f.color,2);
  else circ(c,x,y,9,null,f.color,2);
  c.restore();continue;
 }
 if(a&&['blade','hero','flame','frost'].includes(f.kind)){
 const sx=a.x*60,sy=a.y*60,angle=Math.atan2(y-sy,x-sx);
 c.save();c.translate(x,y);c.rotate(angle);c.shadowColor=f.color;c.shadowBlur=12;
 if(f.kind==='blade'||f.kind==='hero'){c.beginPath();c.arc(-12,0,24,-1.15,1.15);c.strokeStyle=f.color;c.lineWidth=5;c.stroke();c.lineWidth=2;c.strokeStyle='#fff';c.stroke();}
 else {for(let j=0;j<6;j++){const q=j*1.047+visualTime*5;circ(c,Math.cos(q)*14,Math.sin(q)*14,3,f.color);}}
 c.restore();
 }
 if(a){let travel=Math.max(0,1-f.ttl/.25),sx=a.x*60,sy=a.y*60;line(c,sx,sy,x,y,f.color+'88',f.kind==='thunder'?4:2.5);circ(c,sx+(x-sx)*travel,sy+(y-sy)*travel,4,'#fff',f.color);}
 if(f.kind==='thunder'&&a){c.beginPath();c.moveTo(a.x*60,a.y*60);for(let j=1;j<6;j++){const q=j/6;c.lineTo(a.x*60+(x-a.x*60)*q+Math.sin(j*9+visualTime*40)*7,a.y*60+(y-a.y*60)*q);}c.lineTo(x,y);c.strokeStyle='#fff4b3';c.lineWidth=2;c.stroke();}
 if(f.radius){const r=f.radius*60*(.5+(.7-f.ttl)*.8);circ(c,x,y,r,f.color+'18',f.color,3);circ(c,x,y,r*.7,null,f.color+'7a',2);}
 else if(f.kind==='burst'){const q=Math.max(0,1-f.ttl/.6);circ(c,x,y,8+q*30,null,f.color,2);for(let i=0;i<12;i++){const ang=i*Math.PI/6,rad=8+q*(20+i%3*7);c.save();c.translate(x+Math.cos(ang)*rad,y+Math.sin(ang)*rad);c.rotate(ang);poly(c,[[0,-2],[7*(1-q)+2,0],[0,2],[-3,0]],f.color);c.restore();}}
 else circ(c,x,y,9,null,f.color,3);c.restore();}
 if(!calm)for(let i=0;i<24;i++){const x=(i*73+visualTime*(m.theme==='ice'?9:5))%600,y=(i*49+visualTime*(m.theme==='ice'?14:3)+Math.sin(visualTime+i)*10)%480;if(m.theme==='ice')circ(c,x,y,1+i%3*.5,'#e4faff99');else if(m.theme==='crimson')circ(c,x,y,1+i%2,'#ffad6677');else if(m.theme==='sakura'){c.save();c.translate(x,y);c.rotate(visualTime+i);ellipse(c,0,0,3,1.5,'#ffc4df88');c.restore();}else ellipse(c,x,y,2,1.2,m.color+'77');}
}
const BOSS_CUES=['Armored','Enraged','Eclipse'];
// Kept off the battle object so alerts are never serialized in a checkpoint.
const battleWarnings=new WeakMap();
function battleWarning(s,boss){
 const current={ward:boss?.eclipseCharge>0?boss.id:null,critical:s.lives>0&&shrineCondition(s)==='critical'};
 const previous=battleWarnings.get(s);
 battleWarnings.set(s,current);
 if(s.phase!=='wave'||s.paused||battleHidden())return;
 if(current.ward!==null&&current.ward!==previous?.ward)playCue('ward');
 else if(current.critical&&!previous?.critical)playCue('danger');
}
function bossChargeRemaining(boss){
 const fields={prismoracle:'oracleCharge',sphinx:'sphinxCharge',reefking:'reefCharge',leviathan:'abyssCharge',briarqueen:'briarCharge',lunar:'lunarCharge',solar:'solarCharge',glassharbinger:'glassCharge',rimedragon:'dragonCharge',monarch:'crystalCharge',archivist:'studyCharge',chronarch:'timeCharge',matriarch:'astralCharge',regent:'mistCharge',sovereign:'jadeCharge',tempest:'tempestCharge',boss:'eclipseCharge'};
 const seconds=boss?.[fields[boss?.type]];
 return Number.isFinite(seconds)&&seconds>0?Math.max(.1,Math.ceil((seconds-1e-8)*10)/10):0;
}
function sphinxRiddleHint(s,boss){
 const mark=TD.etcherMarked(boss),hero=s.hero,remaining=hero?Math.max(0,hero.skillCd||0):0;
 const cast=hero?(remaining>0?'Skill ready in '+Math.max(.1,Math.ceil(remaining*10)/10).toFixed(1)+'s':'Hero skill ready'):'No hero equipped';
 return 'Opal riddle · '+(mark?'Marked! Cast hero skill · Mark '+Math.max(.1,Math.ceil(boss.etcherTime*10)/10).toFixed(1)+'s':'Apply Moon Etcher mark!')+' · '+cast;
}
function bossHud(s,el,write){
 const boss=s.enemies.find(e=>TD.isBoss(e.type)&&e.hp>0),bar=el('td-boss-bar');
 if(!bar)return boss;
 bar.hidden=!boss;
 if(!boss)return;
 const oracle=boss.type==='prismoracle',sphinx=boss.type==='sphinx',reefking=boss.type==='reefking',leviathan=boss.type==='leviathan',briarqueen=boss.type==='briarqueen',lunar=boss.type==='lunar',solar=boss.type==='solar',harbinger=boss.type==='glassharbinger',dragon=boss.type==='rimedragon',monarch=boss.type==='monarch',archivist=boss.type==='archivist',chronarch=boss.type==='chronarch',matriarch=boss.type==='matriarch',regent=boss.type==='regent',sovereign=boss.type==='sovereign',tempest=boss.type==='tempest',empress=boss.type==='empress',mirrors=empress?TD.mirrorGuards(s,boss).length:0;
 const name=TD.ENEMIES[boss.type].name;
 const countdown=el('td-boss-countdown'),remaining=bossChargeRemaining(boss);
 if(countdown){countdown.hidden=remaining<=0;if(remaining>0)write('td-boss-countdown',remaining.toFixed(1)+'s');}
 const alert=el('td-eclipse-alert');
 if(alert){alert.hidden=oracle?!(boss.oracleCharge>0):sphinx?!(boss.sphinxCharge>0):reefking?!(boss.reefCharge>0):leviathan?!(boss.abyssCharge>0):briarqueen?!(boss.briarCharge>0):lunar?!(boss.lunarCharge>0||boss.lunarVeil>0):solar?!(boss.solarCharge>0):harbinger?!(boss.glassCharge>0):dragon?!(boss.dragonCharge>0):monarch?!(boss.crystalCharge>0):archivist?!(boss.studyCharge>0):chronarch?!(boss.timeCharge>0):matriarch?!(boss.astralCharge>0):regent?!(boss.mistCharge>0):sovereign?!(boss.jadeCharge>0):tempest?!(boss.tempestCharge>0||boss.tempestDash>0):empress?!mirrors:!(boss.eclipseCharge>0);write('td-eclipse-alert',oracle?'Threefold Rite · '+['damage','control','support'].map(role=>((boss.oracleRoles||[]).includes(role)?'✓ ':'○ ')+ROLE_LABELS[role]).join(' · '):sphinx?sphinxRiddleHint(s,boss):reefking?'Pearl chorus · '+Math.min(2,boss.reefSources?.length||0)+'/2 protected guardians!':leviathan?'Tidal grasp · Hero outside 2.6 tiles! '+Math.min(.8,boss.abyssEscape||0).toFixed(1)+'/0.8s':briarqueen?'Briar crown · Freeze or silence the linked Herald!':lunar?(boss.lunarVeil>0?'Lunar shroud · Hero or area damage!':'Lunar charge · Hero + Moon Beacon nearby!'):solar?'Solar surge · Burn + slow or freeze!':harbinger?'Glass ritual · Break linked shields! '+TD.glassLinks(s,boss).length+' remaining':dragon?'Rime breath · Ignite the Dragon!':monarch?'Crystal ward · Break shield! '+Math.ceil(boss.shield||0)+' HP':archivist?'Archive seal · '+(boss.studyHits||0)+'/2 normal hero hits!':chronarch?'Time lock · '+(boss.timeSources?.length||0)+'/3 different guardians!':matriarch?'Constellation · Move hero within 2.4 tiles!':regent?'Mist veil · Slow or freeze!':sovereign?'Healing ritual · Deal 8% max HP!':tempest?'Storm rush · Slow or freeze!':empress?'Reflection ward · Clear both mirrors!':'Warding · Hit with a hero skill!');}
 const phase=oracle?(boss.oracleCharge>0?1:boss.oracleRecover>0?2:0):sphinx?(boss.sphinxCharge>0?1:boss.sphinxRecover>0?2:0):reefking?(boss.reefCharge>0?1:boss.reefRecover>0?2:0):leviathan?(boss.abyssCharge>0?1:boss.abyssRecover>0?2:0):briarqueen?(boss.briarCharge>0?1:boss.briarRecover>0?2:0):lunar?(boss.lunarCharge>0?1:boss.lunarVeil>0||boss.lunarRecover>0?2:0):solar?(boss.solarCharge>0?1:boss.solarRecover>0?2:0):harbinger?(boss.glassCharge>0?1:boss.glassRecover>0?2:0):dragon?(boss.dragonCharge>0?1:boss.dragonRecover>0?2:0):monarch?(boss.crystalCharge>0?1:boss.crystalRecover>0?2:0):archivist?(boss.studyCharge>0?1:boss.studyRecover>0?2:0):chronarch?(boss.timeCharge>0?1:boss.timeRecover>0?2:0):matriarch?(boss.astralCharge>0?1:boss.astralRecover>0?2:0):regent?(boss.mistCharge>0?1:boss.mistRecover>0?2:0):sovereign?(boss.jadeCharge>0?1:boss.jadeRecover>0?2:0):tempest?(boss.tempestDash>0?2:boss.tempestCharge>0?1:0):empress?(boss.mirrorAwakened?(mirrors?1:2):0):BOSS_CUES[boss.phase]?boss.phase:0;
 if(bar.getAttribute('data-phase')!==String(phase))bar.setAttribute('data-phase',phase);
 if(bar.getAttribute('data-boss')!==boss.type)bar.setAttribute('data-boss',boss.type);
 write('td-boss-name',name.toUpperCase());
 write('td-boss-phase',oracle?(phase===1?'Threefold rite charging':phase===2?(boss.oracleBroken?'Rite interrupted':'Prism shield raised'):'Oracle guard'):sphinx?(phase===1?'Opal riddle charging':phase===2?(boss.sphinxBroken?'Riddle interrupted':'Mantas summoned'):'Sphinx guard'):reefking?(phase===1?'Pearl chorus charging':phase===2?(boss.reefBroken?'Chorus interrupted':'Pearl shield restored'):'Reef guard'):leviathan?(phase===1?'Tidal grasp charging':phase===2?(boss.abyssBroken?'Tidal grasp evaded':'Hero movement locked'):'Abyssal guard'):briarqueen?(phase===1?'Crown charging':phase===2?(boss.briarBroken?'Crown interrupted':'Crown shield granted'):'Briar guard'):lunar?(phase===1?'Lunar shroud charging':phase===2?(boss.lunarBroken?'Shroud interrupted':boss.lunarVeil>0?'Veiled · normal guardian targets blocked':'Shroud faded'):'Lunar guard'):solar?(phase===1?'Solar surge charging':phase===2?(boss.solarBroken?'Surge interrupted':'Escort haste granted'):'Solar guard'):harbinger?(phase===1?'Glass ritual charging':phase===2?(boss.glassBroken?'Ritual interrupted':'Escort shields transferred'):'Glass guard'):dragon?(phase===1?'Rime breath charging':phase===2?(boss.dragonBroken?'Breath interrupted':'Escort frost armor'):'Rime guard'):monarch?(phase===1?'Crystal ward charging':phase===2?(boss.crystalBroken?'Ward shattered':'Lattice escort summoned'):'Crystal guard'):archivist?(phase===1?'Archive seal charging':phase===2?(boss.studyBroken?'Seal broken':'Hero skill recovery sealed'):'Archive guard'):chronarch?(phase===1?'Time lock charging':phase===2?(boss.timeBroken?'Time lock broken':'Guardians time-locked'):'Clockwork guard'):matriarch?(phase===1?'Constellation charging':phase===2?(boss.astralBlocked?'Constellation broken':'Moths summoned'):'Astral guard'):regent?(phase===1?'Veil charging':phase===2?(boss.mistBlocked?'Veil dispersed':'Escort shielded'):'Mist guard'):sovereign?(phase===1?'Healing ritual':phase===2?(boss.jadeBroken?'Ritual broken':'Health restored'):'Jade guard'):tempest?(phase===2?'Dashing':phase===1?'Charging':boss.tempestRecover>0?'Grounded / recovering':'Storm guard'):empress?(phase===0?'Crowned':phase===1?mirrors+' reflection'+(mirrors===1?'':'s')+' · −45% damage':'Unmasked'):BOSS_CUES[phase]);
 for(const [id,suffix] of [['td-boss-health','health'],['td-boss-shield','shield']]){
  const meter=el(id),label=name+' '+suffix;
  if(meter&&meter.getAttribute('aria-label')!==label)meter.setAttribute('aria-label',label);
 }
 const meter=(id,fill,amount,capacity)=>{
  const node=el(id),ink=el(fill);
  const percent=Math.round(Math.min(100,Math.max(0,(amount||0)/Math.max(1,capacity||0)*100)));
  if(node&&node.getAttribute('aria-valuenow')!==String(percent))node.setAttribute('aria-valuenow',percent);
  if(ink&&ink.style.width!==percent+'%')ink.style.width=percent+'%';
 };
 meter('td-boss-health','td-boss-life',boss.hp,boss.maxHp);
 const shield=el('td-boss-shield');
 if(shield){shield.hidden=!(boss.shield>0);if(!shield.hidden)meter('td-boss-shield','td-boss-shield-fill',boss.shield,boss.maxShield);}
 return boss;
}
function syncAikoBuffs(g){
 const active=g.td.towers.filter(t=>t.aikoRange>0);
 if(!active.length&&!g.tdAikoBuffsShown)return;g.tdAikoBuffsShown=active.length>0;
 const cells=new Map(active.map(t=>[t.cell,t]));
 for(const el of root.document?.querySelectorAll?.('.td-grid [data-td-cell]')||[]){
  const t=cells.get(Number(el.dataset.tdCell)),state=t?'woven':'';
  if((el.dataset.aikoBuff||'')===state)continue;
  const old=el.getAttribute('aria-label').replace(/ · Beacon Weave range boost/g,'');
  if(state){el.dataset.aikoBuff=state;el.setAttribute('aria-label',old+' · Beacon Weave range boost');}
  else{delete el.dataset.aikoBuff;el.setAttribute('aria-label',old);}
 }
}
function syncAikoAim(g){
 const s=g.td,counts=g.tdMode==='skill'&&s.hero?.type==='aiko'?TD.aikoSupportArea(s):null,foes=counts?TD.heroSkillArea(s):null;
 if(!counts&&!g.tdAikoAimShown)return;g.tdAikoAimShown=!!counts;
 for(const cell of root.document?.querySelectorAll?.('.td-grid [data-td-cell]')||[]){
  const i=Number(cell.dataset.tdCell),state=counts&&foes[i]>0?foes[i]+' foes · '+counts[i]+' guardians woven':'';
  if((cell.dataset.aikoAim||'')===state)continue;
  const old=cell.getAttribute('aria-label').replace(/ · \d+ foes · \d+ guardians woven/g,'');
  if(state){cell.dataset.aikoAim=state;cell.setAttribute('aria-label',old+' · '+state);}
  else{delete cell.dataset.aikoAim;cell.setAttribute('aria-label',old);}
 }
}
function syncReefChorus(g){
 const tiles=TD.reefChorusTiles(g.td),hint=root.document?.getElementById('td-reef-chorus-hint');
 if(hint){hint.hidden=!tiles;const count=tiles?tiles.filter(x=>x===1).length:0;const label=count+' new protected attacker'+(count===1?'':'s')+' in range · ◉ ready / ✓ hit';if(tiles&&hint.textContent!==label)hint.textContent=label;}
 if(!tiles&&!g.tdReefTilesShown)return;
 g.tdReefTilesShown=!!tiles;
 const cells=root.document?.querySelectorAll?.('.td-grid [data-td-cell]')||[];
 for(const cell of cells){const state=tiles?(tiles[Number(cell.dataset.tdCell)]===2?'hit':tiles[Number(cell.dataset.tdCell)]===1?'ready':''):'';
  if((cell.dataset.reefChorus||'')===state)continue;
  const old=cell.getAttribute('aria-label').replace(/ · (?:Pearl chorus hit|Protected attacker in range)/g,'');
  if(state){cell.dataset.reefChorus=state;cell.setAttribute('aria-label',old+' · '+(state==='hit'?'Pearl chorus hit':'Protected attacker in range'));}
  else{delete cell.dataset.reefChorus;cell.setAttribute('aria-label',old);}
 }
}
function syncAbyssMove(g){
 const s=g.td,tiles=g.tdMode==='move'?TD.abyssSafeTiles(s):null;
 const hint=root.document?.getElementById('td-grasp-move-hint');if(hint)hint.hidden=!tiles;
 const cells=root.document?.querySelectorAll?.('.td-grid [data-td-cell]')||[];
 for(const cell of cells){
  const state=tiles?(tiles[Number(cell.dataset.tdCell)]?'safe':'inside'):'';
  if((cell.dataset.tdGrasp||'')===state)continue;
  const old=cell.getAttribute('aria-label').replace(/ · (?:Outside|Inside) Tidal Grasp now/g,'');
  if(state){cell.dataset.tdGrasp=state;cell.setAttribute('aria-label',old+' · '+(state==='safe'?'Outside':'Inside')+' Tidal Grasp now');}
  else{delete cell.dataset.tdGrasp;cell.setAttribute('aria-label',old);}
 }
}
function mount(g,rerender){stop();if(!g?.td||g.finished||typeof requestAnimationFrame!=='function'||typeof document.createElement!=='function')return;
 canvas=document.getElementById('td-canvas');if(!canvas)return;context=canvas.getContext('2d');if(!context)return;active=g;loadRealmArt(g.td.map);loadArt();base=terrainLayer(g.td);const s=g.td;
 const el=id=>document.getElementById(id),write=(id,v)=>{const e=el(id);if(e&&e.textContent!==String(v))e.textContent=v;};let phase=s.phase,lastPaint=0;
 let finaleStart=null;
 const waveTotal=s.phase==='wave'?TD.waveQueue(s.wave,s.map,s.mode,s.scenario).length:0;
 battleVisibilityHandler=()=>{
  last=acc=0; // never advance by time spent outside the visible game
  if(s.phase!=='wave')return;
  if(battleHidden()){
   if(!s.paused||g.tdExitBattle?.wasPaused===false){s.paused=true;autoPausedBattles.add(s);}
  }else if(autoPausedBattles.has(s)){rerender();}
 };
 document.addEventListener?.('visibilitychange',battleVisibilityHandler);
 if(battleHidden())battleVisibilityHandler();
 function loop(now){if(active!==g)return;const dt=last?Math.min(.15,(now-last)/1000):0;last=now;
 if(!battleHidden()&&!s.paused){
  visualTime+=dt;
  if(s.phase!=='wave')s.effects=s.effects.filter(f=>(f.ttl-=dt)>0);
 }
 if(!battleHidden()&&!s.paused&&s.phase==='wave'){acc=Math.min(.45,acc+dt*s.speed);while(acc>=.025){TD.step(s,.025);acc-=.025;if(s.phase!=='wave')break;}}
 write('td-wave',s.wave+'/'+(s.mode==='survival'?'∞':s.totalWaves));write('td-gold',s.gold);write('td-lives',s.lives+'/'+s.maxLives);write('td-kills',s.kills);write('td-notice',s.notice);write('td-guardian-budget',guardianBudget(s,g));
 const selectedTower=TD.towerAt(s,g.tdCell),bindStatus=el('td-bind-status');
 if(selectedTower?.type==='moon')write('td-moon-charge','Moon Lance · '+(selectedTower.focusHits||0)+'/3 consecutive hits');
 if(selectedTower&&bindStatus){bindStatus.hidden=!TD.binderSource(s,selectedTower);if(el('td-warder-status'))el('td-warder-status').hidden=!TD.warderSource(s,selectedTower);const stats=TD.stats(selectedTower,s);write('td-selected-interval',stats.interval.toFixed(2)+' SEC');write('td-selected-damage',stats.damage+' DMG');write('td-selected-range',stats.range.toFixed(1)+' RNG');if(el('td-siren-status'))el('td-siren-status').hidden=!TD.sirenSource(s,selectedTower);if(el('td-pearl-status'))el('td-pearl-status').hidden=!TD.pearlSource(s,selectedTower);if(el('td-aiko-status')){el('td-aiko-status').hidden=!(selectedTower.aikoRange>0);if(selectedTower.aikoRange>0)write('td-aiko-status','✧ Beacon Weave · range +20% · '+Math.max(.1,Math.ceil(selectedTower.aikoRange*10)/10).toFixed(1)+'s');}if(el('td-time-lock'))el('td-time-lock').hidden=!(selectedTower.timeLock>0);if(el('td-relay-status'))write('td-relay-status',TD.relayActive(s,selectedTower.cell)?'Gear Relay · Hero in range':'Gear Relay · Hero outside range');}
 if(selectedTower&&el('td-live-target')&&now-lastPaint>=1000/30){write('td-live-target',targetPreviewText(s,selectedTower));const label=el('td-live-conditions');if(label){const conditions=targetConditionsText(s,selectedTower);label.hidden=!conditions;write('td-live-conditions',conditions);}}
 if(selectedTower){const u=nextUpgrade(s,selectedTower);if(u){write('td-upgrade-damage',u.damage);write('td-upgrade-range',u.range);write('td-upgrade-interval',u.interval);write('td-upgrade-afford',s.gold>=u.cost?'Ready · '+u.cost+' gold':u.cost-s.gold+' more gold needed');}}
 if(s.practiceStats)write('td-practice-detail',TD.practiceObjective(s).detail);
 write('td-battle-phase',battlePhase(s));
 const shrine=el('td-shrine-status'),condition=shrineCondition(s);
 if(shrine&&shrine.dataset.condition!==condition){shrine.dataset.condition=condition;write('td-shrine-status',shrineLabel(condition));}
 const wavebar=el('td-wave-progress'),meter=el('td-wave-meter');
 if(wavebar&&meter&&s.phase==='wave'){
  const percent=String(wavePercent(s,waveTotal));
  write('td-active-count',s.enemies.length);write('td-incoming-count',s.spawnQueue.length);write('td-wave-percent',percent+'%');
  if(meter.getAttribute('aria-valuenow')!==percent){wavebar.style.width=percent+'%';meter.setAttribute('aria-valuenow',percent);}
 }
 if(s.hero){const h=s.hero,leech=el('td-hero-leech'),weaver=el('td-hero-weaver'),rate=el('td-hero-rate'),percent=Math.round(TD.heroRecovery(s)*100);if(rate){rate.hidden=percent===100;write('td-hero-rate','Skill recovery · '+percent+'%');}if(leech)leech.hidden=!TD.heroLeechSource(s);if(el('td-hero-undertow'))el('td-hero-undertow').hidden=TD.heroMovementRecovery(s)===1;if(el('td-hero-anchor'))el('td-hero-anchor').hidden=!TD.heroAnchorSource(s);if(weaver)weaver.hidden=!TD.heroWeaverSource(s);if(el('td-hero-seal'))el('td-hero-seal').hidden=!(h.sealTime>0);if(el('td-hero-grasp-lock'))el('td-hero-grasp-lock').hidden=!(h.graspLock>0);if(el('td-hero-relays'))write('td-hero-relays','⚙ Powered relays · '+TD.heroRelayCountAt(s,h.cell));if(el('td-hero-script'))write('td-hero-script',TD.heroAttackFactorAt(s,h.cell)>1?'▤ Scriptorium · basic attacks +30%':'▤ Move onto a Scriptorium Sigil');const heroPower=TD.heroCombatStats(h,s);write('td-hero-power','Basic '+heroPower.attackDamage.toFixed(1)+' · Skill '+heroPower.skillDamage.toFixed(1));write('td-hero-lv','Lv. '+h.level);write('td-skill-text',h.skillCd>0?Math.ceil(h.skillCd)+'s':TD.HEROES[h.type].skill);const xp=el('td-xp');if(xp)xp.style.width=(h.level>=5?100:h.xp%100)+'%';const btn=el('td-skill');if(btn)btn.disabled=s.phase!=='wave'||h.skillCd>0||s.paused;const mv=el('td-move');if(mv){mv.disabled=h.moveCd>0;write('td-move',heroMoveLabel(s));}}
 battleWarning(s,bossHud(s,el,write));
 const finale=!battleHidden()&&!motionReduced()&&s.phase==='won'&&s.effects.some(f=>f.kind==='defeat'&&f.style==='eclipse');
 if(finale&&finaleStart===null)finaleStart=now;
 if(!(finale&&now-finaleStart<800)&&(settle(g)||phase!==s.phase)){if(phase==='wave')playCue(s.phase==='won'?'win':s.phase==='lost'?'lost':'clear');stop();rerender();return;}
 if(!battleHidden()&&now-lastPaint>=1000/30){if(g.tdMode==='move')syncAbyssMove(g);syncReefChorus(g);syncAikoAim(g);syncAikoBuffs(g);draw(g);lastPaint=now;}raf=requestAnimationFrame(loop);}
 if(g.tdMode==='move')syncAbyssMove(g);syncReefChorus(g);syncAikoAim(g);syncAikoBuffs(g);draw(g);raf=requestAnimationFrame(loop);
}
function handle(g,d){
 if(!g||g.type!=='tower')return false;
 if(g.tdNewBattle&&!g.td){
  const pending=g.tdNewBattle;
  if(d.tdAction==='keepCheckpoint'){
   g.tdNewBattle=null;
   focusBattleControl(pending.origin==='nextRealm'?'[data-td-action="nextRealm"]':pending.mode==='survival'?'#td-jump-endless':'[data-td-map="'+pending.map+'"]');
  }
  if(d.tdAction==='replaceCheckpoint'){
   const latest=replacementSnapshot(savedBattle());
   if(JSON.stringify(latest)!==JSON.stringify(pending.snapshot)){
    pending.snapshot=latest;pending.changed=true;focusBattleControl('[data-td-action="keepCheckpoint"]');return true;
   }
   const p=progress();
   if(pending.mode==='survival'||unlocked(p,pending.map))startBattle(g,pending.map,pending.mode,p);
   g.tdNewBattle=null;
   focusBattleControl(g.td?'#td-battle-phase':'#td-jump-campaign');
  }
  return true;
 }
 if(g.tdExitBattle){
  if(d.tdAction==='stayBattle'){
   if(g.td?.phase==='wave')g.td.paused=g.tdExitBattle.wasPaused||autoPausedBattles.has(g.td);
   g.tdExitBattle=null;restoreSettingFocus('.td-game [data-td-action="campaign"]');
  }
  if(d.tdAction==='leaveBattle'){
   backToMaps(g);g.tdTalentTab=false;
   restoreSettingFocus(savedBattle()?'#td-jump-resume':'#td-jump-campaign');
  }
  return true;
 }
 if(d.tdAction==='sound'){toggleSound();return true;}
 if(d.tdAction==='exportCampaign'&&!g.td){
  g.tdExportOpen=!g.tdExportOpen;g.tdCopyAttempt=null;g.tdBackupMode=null;g.tdBackupReview=null;g.tdRestoreCandidate=null;g.tdRestoreResult=null;
  restoreSettingFocus('[data-td-action="exportCampaign"]');return true;
 }
 if(d.tdAction==='showBackupReview'&&!g.td&&g.tdExportOpen){
  g.tdBackupMode='review';g.tdCopyAttempt=null;g.tdBackupReview=null;g.tdRestoreCandidate=null;g.tdRestoreResult=null;restoreSettingFocus('#td-review-text');return true;
 }
 if(d.tdAction==='showCampaignExport'&&!g.td&&g.tdExportOpen){
  g.tdBackupMode=null;g.tdBackupReview=null;g.tdRestoreCandidate=null;g.tdRestoreResult=null;restoreSettingFocus('[data-td-action="showBackupReview"]');return true;
 }
 if(d.tdAction==='reviewCampaignBackup'&&!g.td&&g.tdExportOpen&&g.tdBackupMode==='review'){
  const text=root.document?.getElementById('td-review-text')?.value??'';
  g.tdBackupReview=inspectCampaignBackup(text);
  root.queueMicrotask?.(()=>{
   const field=root.document?.getElementById('td-review-text');
   if(field&&text.length<=campaignTextLimit)field.value=text;
   root.document?.querySelector('[data-td-action="reviewCampaignBackup"]')?.focus({preventScroll:true});
  });
  return true;
 }
 if(d.tdAction==='prepareCampaignRestore'&&!g.td&&g.tdExportOpen&&g.tdBackupMode==='review'){
  const text=root.document?.getElementById('td-review-text')?.value??'';
  const fresh=inspectCampaignBackup(text),verified=g.tdBackupReview?.campaign;
  if(!verified||!fresh.campaign||!sameBackupShape(verified,fresh.campaign)){
   g.tdBackupReview={error:'The backup changed. Verify it again before restoring.'};
   root.queueMicrotask?.(()=>{
    const field=root.document?.getElementById('td-review-text');
    if(field&&text.length<=campaignTextLimit)field.value=text;
    field?.focus({preventScroll:true});
   });
   return true;
  }
  const unavailable=restoreUnavailable();
  if(unavailable){g.tdBackupReview={error:unavailable};return true;}
  g.tdRestoreCandidate=fresh.campaign;g.tdRestoreResult=null;g.tdBackupMode='restore';
  restoreSettingFocus('[data-td-action="cancelCampaignRestore"]');return true;
 }
 if(d.tdAction==='cancelCampaignRestore'&&!g.td&&g.tdBackupMode==='restore'&&g.tdRestoreCandidate){
  g.tdRestoreCandidate=null;g.tdRestoreResult=null;g.tdBackupMode='review';
  root.queueMicrotask?.(()=>{
   const field=root.document?.getElementById('td-review-text');
   if(field){field.value=campaignExport(g.tdBackupReview.campaign);field.focus({preventScroll:true});}
  });
  return true;
 }
 if(d.tdAction==='confirmCampaignRestore'&&!g.td&&g.tdExportOpen&&g.tdBackupMode==='restore'&&g.tdRestoreCandidate){
  g.tdRestoreResult=writeCampaignRestore(g.tdRestoreCandidate);
  if(g.tdRestoreResult.success){
   g.tdRestoreCandidate=null;g.tdBackupReview=null;
   restoreSettingFocus('[data-td-action="showCampaignExport"]');
  }
  return true;
 }
 if(d.tdAction==='copyCampaignExport'&&!g.td&&g.tdExportOpen){
  const field=root.document?.getElementById('td-export-text');
  if(!field)return true;
  const value=field.value, attempt={};g.tdCopyAttempt=attempt;
  void writeCampaignClipboard(field).then(copied=>{
   if(g.tdCopyAttempt!==attempt||!g.tdExportOpen||g.td)return;
   const visible=root.document?.getElementById('td-export-text');
   const status=root.document?.getElementById('td-copy-result');
   if(!visible||visible.value!==value||!status)return;
   status.textContent=copied?'Campaign backup copied. Paste it somewhere safe.':'Automatic copy was unavailable. Use your device’s Copy command on the selected text.';
   if(copied)root.document?.querySelector('[data-td-action="copyCampaignExport"]')?.focus({preventScroll:true});
   else selectCampaignText(visible);
  });
  return true;
 }
 if(d.tdAction==='selectExport'&&!g.td&&g.tdExportOpen){
  root.queueMicrotask?.(()=>{
   const field=root.document?.getElementById('td-export-text');
   if(field)selectCampaignText(field);
  });
  return true;
 }
 if(d.tdAction==='battleSettings'&&g.td&&!g.finished){
  g.tdSettingsOpen=!g.tdSettingsOpen;restoreSettingFocus('[data-td-action="battleSettings"]');return true;
 }
 if(d.tdAction==='calmEffects'&&(!g.td||g.tdSettingsOpen)){
  if(!motionPreference?.matches){calmEffects=!calmEffects;try{localStorage.setItem(effectsKey,calmEffects?'calm':'full');}catch{}}
  restoreSettingFocus('[data-td-action="calmEffects"]');return true;
 }
 if(d.tdAction==='volume'&&(!g.td||g.tdSettingsOpen)){
  if(Object.hasOwn(VOLUMES,d.tdVolume)){setSoundVolume(d.tdVolume);restoreSettingFocus('[data-td-volume="'+d.tdVolume+'"]');}
  return true;
 }
 if(d.tdSkilltrain&&!g.td){trainSkill(progress(),g.tdHero||'akira',d.tdSkilltrain);return true;}
 if(d.tdQuest!==undefined&&!g.td){claimQuest(progress(),Number(d.tdQuest));return true;}
 if(d.tdLoot&&!g.td){g.tdPendingSalvage=null;g.tdLootNotice='';equipLoot(progress(),d.tdLoot,g.tdHero||'akira');return true;}
 if(d.tdSalvage&&!g.td){
  const item=lootBag(progress()).find(x=>x.id===d.tdSalvage);
  g.tdRefine=null;g.tdPendingSalvage=salvageYield(item)?item.id:null;g.tdLootNotice='';return true;
 }
 if(d.tdAction==='lootProtect'&&!g.td){g.tdPendingSalvage=null;g.tdLootNotice='';toggleLootProtection(progress(),d.tdItem);return true;}
 if(d.tdAction==='cancelSalvage'&&!g.td){g.tdPendingSalvage=null;return true;}
 if(d.tdAction==='confirmSalvage'&&!g.td){
  if(!d.tdItem||g.tdPendingSalvage!==d.tdItem)return true;
  const reward=salvageLoot(progress(),d.tdItem);g.tdPendingSalvage=null;
  g.tdLootNotice=reward?'Salvaged · +'+reward+' forge shards.':'This item cannot be salvaged.';return true;
 }
 if(d.tdAction==='lootFilter'&&!g.td&&Object.hasOwn(LOOT_FILTERS,d.tdFilter)){g.tdRefine=null;g.tdPendingSalvage=null;g.tdLootFilter=d.tdFilter;return true;}
 if(d.tdAction==='refineStart'&&!g.td){
  const q=refineQuote(progress(),d.tdItem);
  g.tdRefine=q?{id:q.item.id,tier:q.item.tier}:null;g.tdPendingSalvage=null;g.tdLootNotice='';return true;
 }
 if(d.tdAction==='refineCancel'&&!g.td){g.tdRefine=null;return true;}
 if(d.tdAction==='refineConfirm'&&!g.td){
  const planned=g.tdRefine;
  if(!planned||planned.id!==d.tdItem)return true;
  const upgraded=refineGear(progress(),planned.id,planned.tier);
  if(upgraded){g.tdLootNotice=rarity[upgraded.tier]+' '+upgraded.slot+' refined.';g.tdRefine=null;}
  return true;
 }
 if(d.tdAction==='gearSuggest'&&!g.td){
  const hero=g.tdHero||'akira',changes=gearSuggestions(progress(),hero);
  g.tdGearPreview=changes.length?{hero,expected:JSON.stringify(changes)}:null;return true;
 }
 if(d.tdAction==='gearSuggestCancel'&&!g.td){g.tdGearPreview=null;return true;}
 if(d.tdAction==='gearSuggestApply'&&!g.td){
  const hero=g.tdHero||'akira',plan=g.tdGearPreview;
  if(!plan||plan.hero!==hero)return true;
  const n=applyGearSuggestions(progress(),hero,plan.expected);
  g.tdGearPreview=null;g.tdLootNotice=n?'Gear upgraded in '+n+' slot'+(n===1?'':'s')+'.':'Your gear changed. Open a new preview.';
  return true;
 }
 if(d.tdAction==='craftToggle'&&!g.td){g.tdCraftOpen=!g.tdCraftOpen;g.tdPendingSalvage=null;return true;}
 if(d.tdAction==='craftSlot'&&!g.td&&g.tdCraftOpen&&lootSlots.includes(d.tdCraft)){g.tdCraftSlot=d.tdCraft;return true;}
 if(d.tdAction==='craftTier'&&!g.td&&g.tdCraftOpen&&['0','1'].includes(d.tdCraft)){g.tdCraftTier=Number(d.tdCraft);return true;}
 if(d.tdAction==='craftConfirm'&&!g.td&&g.tdCraftOpen){
  const item=craftGear(progress(),g.tdCraftSlot||'Armor',g.tdCraftTier??0);
  if(item){g.tdLootFilter='available';g.tdPendingSalvage=null;g.tdLootNotice=rarity[item.tier]+' '+item.slot+' crafted.';}
  return true;
 }
 if(d.tdAction==='forge'&&!g.td){
  const id=g.tdHero||'akira',offer=forgeOffer(progress(),id);
  g.tdForgeNotice='';g.tdForgePreview=offer?{id,from:offer.from}:null;return true;
 }
 if(d.tdAction==='forgeCancel'&&!g.td){g.tdForgePreview=null;return true;}
 if(d.tdAction==='forgeConfirm'&&!g.td){
  const id=g.tdHero||'akira',preview=g.tdForgePreview;
  if(!preview||preview.id!==id)return true;
  if(forge(progress(),id,preview.from)){g.tdForgeNotice='Weapon upgraded to '+rarity[preview.from+1]+'.';g.tdForgePreview=null;}
  return true;
 }
 if(d.tdAction==='heroCompare'&&!g.td){g.tdHeroCompare=!g.tdHeroCompare;restoreSettingFocus('[data-td-action="heroCompare"]');return true;}
 if(d.tdHeroCompareMode&&!g.td&&g.tdHeroCompare&&['base','equipped'].includes(d.tdHeroCompareMode)){g.tdHeroCompareMode=d.tdHeroCompareMode;restoreSettingFocus('[data-td-hero-compare-mode="'+d.tdHeroCompareMode+'"]');return true;}
 if(d.tdHero&&TD.HEROES[d.tdHero]&&!g.td){g.tdHero=d.tdHero;g.tdRefine=null;g.tdGearPreview=null;g.tdForgePreview=null;g.tdForgeNotice='';g.tdPendingSalvage=null;g.tdLootNotice='';restoreSettingFocus('[data-td-hero="'+d.tdHero+'"]');return true;}
 if(d.tdDifficulty&&TD.DIFFICULTIES[d.tdDifficulty]&&!g.td){g.tdDifficulty=d.tdDifficulty;restoreSettingFocus('[data-td-difficulty="'+d.tdDifficulty+'"]');return true;}
 if(d.tdTrain&&!g.td){train(progress(),d.tdTrain);return true;}
 if(!g.td&&g.tdDirectCampaign&&d.tdAction==='closeDirectCampaign'){g.tdDirectCampaign=false;root.queueMicrotask?.(()=>{root.scrollTo?.(0,0);root.document?.getElementById('ss-hub-title')?.focus({preventScroll:true});});return true;}
 if(!g.td&&g.tdDirectHero&&d.tdAction==='closeDirectHero'){g.tdDirectHero=false;g.tdHeroCompare=true;root.queueMicrotask?.(()=>{root.scrollTo?.(0,0);root.document?.getElementById('ss-hub-title')?.focus({preventScroll:true});});return true;}
 if(!g.td&&g.tdDirectTraining&&d.tdAction==='closeDirectTraining'){g.tdDirectTraining=false;root.queueMicrotask?.(()=>{root.scrollTo?.(0,0);root.document?.getElementById('ss-hub-title')?.focus({preventScroll:true});});return true;}
 if(!g.td&&g.tdDirectBrief&&d.tdAction==='closeDirectBrief'){g.tdDirectBrief=false;g.tdBriefOpen=false;g.tdBriefRoster=false;root.queueMicrotask?.(()=>{root.scrollTo?.(0,0);root.document?.getElementById('ss-hub-title')?.focus({preventScroll:true});});return true;}
 if(!g.td&&g.tdDirectGuide&&['closeDirectGuide','guardianCodex'].includes(d.tdAction)){g.tdDirectGuide=false;g.tdGuardianCodexOpen=false;root.queueMicrotask?.(()=>{root.scrollTo?.(0,0);root.document?.getElementById('ss-hub-title')?.focus({preventScroll:true});});return true;}
 if(!g.td&&g.tdGuardianCodexOpen&&d.tdAction==='clearGuardianQuery'){g.tdGuardianQuery='';restoreSettingFocus('#td-guardian-query');return true;}
 if(d.tdAction==='guardianCodex'&&!g.td){g.tdGuardianCodexOpen=!g.tdGuardianCodexOpen;restoreSettingFocus('[data-td-action="guardianCodex"]');return true;}
 if(!g.td&&g.tdGuardianCodexOpen&&Object.hasOwn(GUARDIAN_CODEX_SORTS,d.tdCodexSort)){g.tdGuardianCodexSort=d.tdCodexSort;restoreSettingFocus('[data-td-codex-sort="'+d.tdCodexSort+'"]');return true;}
 if(!g.td&&g.tdGuardianCodexOpen&&Object.hasOwn(ROLE_LABELS,d.tdGuardianCodex)){g.tdGuardianCodexFilter=d.tdGuardianCodex;restoreSettingFocus('[data-td-guardian-codex="'+d.tdGuardianCodex+'"]');return true;}
 if(!g.td&&g.tdCodexOpen&&d.tdAction==='clearEnemyQuery'){g.tdEnemyQuery='';restoreSettingFocus('#td-enemy-query');return true;}
 if(d.tdAction==='codex'&&!g.td){g.tdCodexOpen=!g.tdCodexOpen;restoreSettingFocus('[data-td-action="codex"]');return true;}
 if(d.tdAction==='codexFilter'&&!g.td&&g.tdCodexOpen&&CODEX_FILTERS.some(([id])=>id===d.tdCodex)){
  g.tdCodexFilter=d.tdCodex;restoreSettingFocus('[data-td-codex="'+d.tdCodex+'"]');return true;
 }
 if(!g.td&&d.tdAction==='blueprintLibrary'){g.tdBlueprintLibraryOpen=!g.tdBlueprintLibraryOpen;g.tdBlueprintDelete=null;restoreSettingFocus('[data-td-action="blueprintLibrary"]');return true;}
 if(!g.td&&['viewBlueprint','askDeleteBlueprint','deleteBlueprint','cancelDeleteBlueprint'].includes(d.tdAction)){
  const map=Number(d.tdPlan),plans=readBlueprints(),plan=plans[map];
  if(d.tdAction==='cancelDeleteBlueprint'){g.tdBlueprintDelete=null;return true;}
  if(!Number.isInteger(map)||!plan)return true;
  if(d.tdAction==='viewBlueprint'){g.tdBlueprintLibraryMap=g.tdBlueprintLibraryMap===map?null:map;g.tdBlueprintDelete=null;}
  if(d.tdAction==='askDeleteBlueprint'&&g.tdBlueprintLibraryMap===map)g.tdBlueprintDelete=JSON.stringify(plan);
  if(d.tdAction==='deleteBlueprint'&&g.tdBlueprintDelete===JSON.stringify(plan)&&g.tdBlueprintLibraryMap===map){
   g.tdBlueprintDelete=null;delete plans[map];try{localStorage.setItem(blueprintKey,JSON.stringify(plans));g.tdBlueprintLibraryNotice='Blueprint removed.';g.tdBlueprintLibraryMap=null;}catch{g.tdBlueprintLibraryNotice='Blueprint could not be removed.';}
  }
  return true;
 }
 if(!g.td&&d.tdAction==='clearRealmQuery'){g.tdRealmQuery='';restoreSettingFocus('#td-realm-query');return true;}
 if(!g.td&&d.tdAction==='bossFilterToggle'){g.tdBossFilterOpen=!g.tdBossFilterOpen;restoreSettingFocus('[data-td-action="bossFilterToggle"]');return true;}
 if(!g.td&&Object.hasOwn(BOSS_FILTERS,d.tdBossFilter)){g.tdBossFilter=d.tdBossFilter;g.tdBossFilterOpen=true;restoreSettingFocus('[data-td-boss-filter="'+d.tdBossFilter+'"]');return true;}
 if(!g.td&&Object.hasOwn(MAP_FILTERS,d.tdMapFilter)){g.tdMapFilter=d.tdMapFilter;restoreSettingFocus('[data-td-map-filter="'+d.tdMapFilter+'"]');return true;}
 if(d.tdAction==='briefRoster'&&!g.td&&g.tdBriefOpen){g.tdBriefRoster=!g.tdBriefRoster;restoreSettingFocus('[data-td-action="briefRoster"]');return true;}
 if(d.tdAction==='terrainBrief'&&!g.td){g.tdBriefOpen=!g.tdBriefOpen;return true;}
 if(['briefPrev','briefNext'].includes(d.tdAction)&&!g.td&&g.tdBriefOpen){
  g.tdBriefMap=Math.min(TD.MAPS.length-1,Math.max(0,(g.tdBriefMap||0)+(d.tdAction==='briefNext'?1:-1)));return true;
 }
 if(d.tdAction==='battleTab'||d.tdAction==='talentTab'){if(!g.td)g.tdTalentTab=d.tdAction==='talentTab';return true;}
 if(!g.td&&d.tdAction==='clearDrillQuery'){g.tdDrillQuery='';restoreSettingFocus('#td-drill-query');return true;}
 if(!g.td&&d.tdDrillStatus&&Object.hasOwn(DRILL_STATUS,d.tdDrillStatus)){g.tdDrillStatus=d.tdDrillStatus;restoreSettingFocus('[data-td-drill-status="'+d.tdDrillStatus+'"]');return true;}
 if(!g.td&&d.tdDrillCategory&&Object.hasOwn(DRILL_CATEGORIES,d.tdDrillCategory)){g.tdDrillCategory=d.tdDrillCategory;restoreSettingFocus('[data-td-drill-category="'+d.tdDrillCategory+'"]');return true;}
 if(d.tdAction==='practiceDrill'&&!g.td&&Object.hasOwn(TD.PRACTICE_SCENARIOS,d.tdDrill)){g.tdPracticeScenario=d.tdDrill;restoreSettingFocus('[data-td-drill="'+d.tdDrill+'"]');return true;}
 if(d.tdAction==='practiceKit'&&!g.td){g.tdPracticeFixed=d.tdKit==='fixed';restoreSettingFocus('[data-td-kit="'+(g.tdPracticeFixed?'fixed':'own')+'"]');return true;}
 if(d.tdAction==='oracleTrial'&&(!g.td||g.finished)){g.td=TD.createOracleTrial();g.tdType='spirit';g.tdCell=11;g.tdMode='build';g.finished=false;g.awarded=false;g.score=0;g.tdRankReward=null;return true;}
 if(d.tdAction==='sphinxTrial'&&(!g.td||g.finished)){g.td=TD.createSphinxTrial();g.tdType='etcher';g.tdCell=11;g.tdMode='build';g.finished=false;g.awarded=false;g.score=0;g.tdRankReward=null;return true;}
 if(d.tdAction==='reefTrial'&&(!g.td||g.finished)){g.td=TD.createReefTrial();g.tdType='spirit';g.tdCell=12;g.tdMode='build';g.finished=false;g.awarded=false;g.score=0;g.tdRankReward=null;return true;}
 if(d.tdAction==='abyssTrial'&&(!g.td||g.finished)){g.td=TD.createAbyssTrial();g.tdType='spirit';g.tdCell=24;g.tdMode='build';g.finished=false;g.awarded=false;g.score=0;g.tdRankReward=null;return true;}
 if(d.tdAction==='briarTrial'&&(!g.td||g.finished)){g.td=TD.createBriarTrial();g.tdType='hunter';g.tdCell=24;g.tdMode='build';g.finished=false;g.awarded=false;g.score=0;g.tdRankReward=null;return true;}
 if(d.tdAction==='lunarTrial'&&(!g.td||g.finished)){g.td=TD.createLunarTrial();g.tdType='beacon';g.tdCell=12;g.tdMode='build';g.finished=false;g.awarded=false;g.score=0;g.tdRankReward=null;return true;}
 if(d.tdAction==='solarTrial'&&(!g.td||g.finished)){g.td=TD.createSolarTrial();g.tdType='flame';g.tdCell=31;g.tdMode='build';g.finished=false;g.awarded=false;g.score=0;g.tdRankReward=null;return true;}
 if(d.tdAction==='prismforgeTrial'&&(!g.td||g.finished)){g.td=TD.createPrismforgeTrial();g.tdType='obsidian';g.tdCell=12;g.tdMode='build';g.finished=false;g.awarded=false;g.score=0;g.tdRankReward=null;return true;}
 if(d.tdAction==='emberglassTrial'&&(!g.td||g.finished)){g.td=TD.createEmberglassTrial();g.tdType='cinderblade';g.tdCell=42;g.tdMode='build';g.finished=false;g.awarded=false;g.score=0;g.tdRankReward=null;return true;}
 if(d.tdAction==='frostspireTrial'&&(!g.td||g.finished)){
  g.td=TD.createFrostspireTrial();g.tdType='rift';g.tdCell=51;g.tdMode='build';g.finished=false;g.awarded=false;g.score=0;g.tdRankReward=null;return true;
 }
 if(d.tdAction==='archiveTrial'&&(!g.td||g.finished)){
  g.td=TD.createArchiveTrial();g.tdType='quill';g.tdCell=23;g.tdMode='build';g.finished=false;g.awarded=false;g.score=0;g.tdRankReward=null;return true;
 }
 if(d.tdAction==='clockworkTrial'&&(!g.td||g.finished)){
  g.td=TD.createClockworkTrial();g.tdType='harp';g.tdCell=23;g.tdMode='build';g.finished=false;g.awarded=false;g.score=0;g.tdRankReward=null;return true;
 }
 if(d.tdAction==='astralTrial'&&(!g.td||g.finished)){
  g.td=TD.createAstralTrial();g.tdType='tide';g.tdCell=23;g.tdMode='build';g.finished=false;g.awarded=false;g.score=0;g.tdRankReward=null;return true;
 }
 if(d.tdAction==='mistTrial'&&(!g.td||g.finished)){
  g.td=TD.createMistTrial();g.tdType='tide';g.tdCell=40;g.tdMode='build';g.finished=false;g.awarded=false;g.score=0;g.tdRankReward=null;return true;
 }
 if(d.tdAction==='sovereignTrial'&&(!g.td||g.finished)){
  g.td=TD.createSovereignTrial();g.tdType='sun';g.tdCell=43;g.tdMode='build';g.finished=false;g.awarded=false;g.score=0;g.tdRankReward=null;return true;
 }
 if(d.tdAction==='tempestTrial'&&(!g.td||g.finished)){
  g.td=TD.createTempestTrial();g.tdType='gale';g.tdCell=13;g.tdMode='build';g.finished=false;g.awarded=false;g.score=0;g.tdRankReward=null;return true;
 }
 if(d.tdAction==='mirrorTrial'&&(!g.td||g.finished)){
  g.td=TD.createMirrorTrial();
  g.tdType='prism';g.tdCell=32;g.tdMode='build';g.finished=false;g.awarded=false;g.score=0;g.tdRankReward=null;
  return true;
 }
 if(d.tdAction==='starterPractice'&&(!g.td||g.finished)){g.tdStarter=true;g.tdPracticeScenario='mixed';g.tdPracticeFixed=true;g.tdDifficulty='normal';return handle(g,{tdAction:'practice'});}
 if(d.tdAction==='opalVanguard'&&(!g.td||g.finished)){g.tdPracticeScenario='opalVanguard';g.tdPracticeFixed=true;g.tdDifficulty='normal';return handle(g,{tdAction:'practice'});}
 if(d.tdAction==='opalEtching'&&(!g.td||g.finished)){g.tdPracticeScenario='opalEtching';g.tdPracticeFixed=true;g.tdDifficulty='normal';return handle(g,{tdAction:'practice'});}
 if(d.tdAction==='beaconNetwork'&&(!g.td||g.finished)){g.tdPracticeScenario='beaconNetwork';g.tdPracticeFixed=true;g.tdDifficulty='normal';return handle(g,{tdAction:'practice'});}
 if(d.tdAction==='oathWatch'&&(!g.td||g.finished)){g.tdPracticeScenario='oathWatch';g.tdPracticeFixed=true;g.tdDifficulty='normal';return handle(g,{tdAction:'practice'});}
 if(d.tdAction==='riptideRun'&&(!g.td||g.finished)){g.tdPracticeScenario='riptideRun';g.tdPracticeFixed=true;g.tdDifficulty='normal';return handle(g,{tdAction:'practice'});}
 if(d.tdAction==='undertowRelay'&&(!g.td||g.finished)){g.tdPracticeScenario='undertowRelay';g.tdPracticeFixed=true;g.tdDifficulty='normal';return handle(g,{tdAction:'practice'});}
 if(d.tdAction==='briarGrove'&&(!g.td||g.finished)){g.tdPracticeScenario='briarGrove';g.tdPracticeFixed=true;g.tdDifficulty='normal';return handle(g,{tdAction:'practice'});}
 if(d.tdAction==='lotusRelay'&&(!g.td||g.finished)){g.tdPracticeScenario='lotusRelay';g.tdPracticeFixed=true;g.tdDifficulty='normal';return handle(g,{tdAction:'practice'});}
 if(d.tdAction==='moonwatch'&&(!g.td||g.finished)){g.tdPracticeScenario='moonwatch';g.tdPracticeFixed=true;g.tdDifficulty='normal';return handle(g,{tdAction:'practice'});}
 if(d.tdAction==='twilightForge'&&(!g.td||g.finished)){g.tdPracticeScenario='twilightForge';g.tdPracticeFixed=true;g.tdDifficulty='normal';return handle(g,{tdAction:'practice'});}
 if(d.tdAction==='lastStand'&&(!g.td||g.finished)){g.tdPracticeScenario='lastStand';g.tdPracticeFixed=true;g.tdDifficulty='normal';return handle(g,{tdAction:'practice'});}
 if(d.tdAction==='glassworks'&&(!g.td||g.finished)){g.tdPracticeScenario='glassworks';g.tdPracticeFixed=true;g.tdDifficulty='normal';return handle(g,{tdAction:'practice'});}
 if(d.tdAction==='rimeForge'&&(!g.td||g.finished)){g.tdPracticeScenario='rimeForge';g.tdPracticeFixed=true;g.tdDifficulty='normal';return handle(g,{tdAction:'practice'});}
 if(['practice','dailyPractice'].includes(d.tdAction)&&(!g.td||g.finished)){
  if(d.tdAction==='dailyPractice'){
   const day=todayDrill();
   if(String(day.day)!==d.tdDay){
    // A menu left open overnight should show the new drill before launching.
    g.td=null;g.finished=false;g.awarded=false;g.score=0;return true;
   }
   const choice=TD.PRACTICE_SCENARIOS[day.scenario];
   g.td=TD.create(choice.map,{mode:'practice',scenario:day.scenario,difficulty:day.difficulty,fixedKit:true});
   g.td.dailyDay=day.day;
  }else{
   g.tdDirectTraining=false;
   g.td=createSelectedPractice(g);
  }
  g.tdType='blade';g.tdCell=null;g.tdMode='build';g.finished=false;g.awarded=false;g.score=0;g.tdRankReward=null;return true;
 }
 if(d.tdAction==='survival'){
  if(queueReplacement(g,0,'survival'))return true;
  if(!g.finished&&g.td?.wave>0&&!confirm('Replace your saved battle?'))return true;
  startBattle(g,0,'survival',progress());return true;
 }
 if(d.tdAction==='nextRealm'&&!g.td){const p=progress(),n=nextRealm(p,g.tdDifficulty||'normal');if(n<0)return true;if(queueReplacement(g,n,'campaign')){g.tdNewBattle.origin='nextRealm';return true;}startBattle(g,n,'campaign',p);focusBattleControl('#td-battle-phase');return true;}
 if(d.tdMap!==undefined){
  const n=Number(d.tdMap),p=progress();
  if(!Number.isInteger(n)||!TD.MAPS[n]||!unlocked(p,n)||queueReplacement(g,n,'campaign'))return true;
  if(g.td&&!g.finished&&g.td.wave>0&&!confirm('Leave this battle and start again?'))return true;
  startBattle(g,n,'campaign',p);return true;
 }
 if(d.tdAction==='resume'&&!g.td){const point=savedBattle(),saved=point?.state;if(saved){if(point.recovered)saved.notice='Backup restored. Prepare for wave '+(saved.wave+1)+'.';g.td=saved;g.tdDifficulty=saved.difficulty;g.tdHero=saved.hero?.type||'akira';g.tdType='blade';g.tdCell=null;g.tdMode='build';g.finished=false;g.awarded=false;g.score=0;}return true;}
 if(d.tdAction==='campaign'){
  if(g.td&&!g.finished&&g.td.wave>0){
   g.tdExitBattle={wasPaused:g.td.paused};
   if(g.td.phase==='wave')g.td.paused=true;
   restoreSettingFocus('[data-td-action="stayBattle"]');
  }else backToMaps(g);
  return true;
 }
 if(!g.td||g.finished)return false;const s=g.td;
 if(d.tdAction==='inspectGuardian'){if(g.tdMode==='build'&&TD.towerAt(s,g.tdCell))focusBattleControl('#td-selected-guardian');return true;}
 if(d.tdAction==='previewDeployBlueprint'&&s.mode==='campaign'&&s.phase==='build'&&s.wave===0&&!s.towers.length&&readBlueprints()[s.map]){g.tdConfirmDeployBlueprint=JSON.stringify(readBlueprints()[s.map]);g.tdBlueprintNotice='';return true;}
 if(d.tdAction==='cancelDeployBlueprint'){g.tdConfirmDeployBlueprint=false;return true;}
 if(d.tdAction==='confirmDeployBlueprint'&&g.tdConfirmDeployBlueprint){const saved=readBlueprints()[s.map],confirmed=g.tdConfirmDeployBlueprint===JSON.stringify(saved);g.tdConfirmDeployBlueprint=false;const error=confirmed?TD.applyFormationBlueprint(s,saved):'Blueprint changed. Review it again.';g.tdBlueprintNotice=error||'Blueprint deployed.';if(!error){g.tdCell=null;g.tdMode='build';}return true;}
 if(d.tdAction==='saveBlueprint'&&s.mode==='campaign'&&s.phase==='build'){
  if(readBlueprints()[s.map])g.tdConfirmBlueprint=true;
  else g.tdBlueprintNotice=saveBlueprint(s)?'Blueprint saved.':'Blueprint could not be saved.';
  return true;
 }
 if(d.tdAction==='confirmBlueprint'&&g.tdConfirmBlueprint&&s.mode==='campaign'&&s.phase==='build'){g.tdConfirmBlueprint=false;g.tdBlueprintNotice=saveBlueprint(s)?'Blueprint updated.':'Blueprint could not be saved.';return true;}
 if(d.tdAction==='cancelBlueprint'){g.tdConfirmBlueprint=false;return true;}
 if(d.tdAction==='formationReview'){g.tdFormationOpen=!g.tdFormationOpen;restoreSettingFocus('[data-td-action="formationReview"]');return true;}
 if(d.tdFormationCell!==undefined){
  const n=Number(d.tdFormationCell);
  if(g.tdFormationOpen&&Number.isInteger(n)&&TD.towerAt(s,n)){
   g.tdMode='build';g.tdCell=n;restoreSettingFocus('[data-td-formation-cell="'+n+'"]');
  }return true;
 }
 if(d.tdAction==='scoutHeroMove'&&s.phase==='build'&&g.tdWaveIntel&&s.hero){g.tdMode='move';g.tdCell=null;s.notice='Scout suggestion: preview a hero destination without moving yet.';focusBattleControl('#td-move');return true;}
 if(s.phase==='build'&&g.tdWaveIntel&&Object.hasOwn(TD.TOWERS,d.tdScoutType)){g.tdType=d.tdScoutType;g.tdMode='plan';g.tdCell=null;s.notice='Scout suggestion: preview '+TD.TOWERS[g.tdType].name+' without spending gold.';focusBattleControl('[data-td-action="plan"]');return true;}
 if(d.tdAction==='clearRosterQuery'){g.tdRosterQuery='';restoreSettingFocus('#td-roster-query');return true;}
 if(d.tdPinFilter==='1'){g.tdPinnedOnly=!g.tdPinnedOnly;restoreSettingFocus('[data-td-pin-filter]');return true;}
 if(d.tdTogglePin&&TD.TOWERS[d.tdTogglePin]){toggleGuardianPin(d.tdTogglePin);restoreSettingFocus('[data-td-toggle-pin="'+d.tdTogglePin+'"]');return true;}
 if(d.tdRosterSort==='price'){g.tdSortPrice=!g.tdSortPrice;restoreSettingFocus('[data-td-roster-sort="price"]');return true;}
 if(d.tdBudgetFilter==='affordable'&&s.phase==='build'){g.tdAffordableOnly=!g.tdAffordableOnly;restoreSettingFocus('[data-td-budget-filter="affordable"]');return true;}
 if(Object.hasOwn(ROLE_LABELS,d.tdRoleFilter)){g.tdRoleFilter=d.tdRoleFilter;restoreSettingFocus('[data-td-role-filter="'+d.tdRoleFilter+'"]');return true;}
 if(d.tdQuick&&Object.hasOwn(TD.TOWERS,d.tdQuick)){handle(g,{tdType:d.tdQuick});restoreSettingFocus('[data-td-quick="'+d.tdQuick+'"]');return true;}
 if(d.tdType&&TD.TOWERS[d.tdType]){
  g.tdType=d.tdType;
  if(g.tdMode==='plan')return true;
  g.tdMode='build';g.tdCell=null;s.notice='Tap a free tile to deploy '+TD.TOWERS[g.tdType].name+'.';return true;
 }
 if(d.tdRelic){TD.chooseRelic(s,d.tdRelic);return true;}if(d.tdSpec){s.notice=TD.specialize(s,g.tdCell,d.tdSpec)||'Guardian ascended!';return true;}if(d.tdTarget){
  if(TD.setTarget(s,g.tdCell,d.tdTarget))restoreSettingFocus('[data-td-target="'+d.tdTarget+'"]');
  return true;
 }
 if(d.tdCell!==undefined){const n=Number(d.tdCell);if(!Number.isInteger(n)||n<0||n>=TD.COLS*TD.ROWS)return true;
 if(g.tdMode==='move'){const err=TD.moveHero(s,n);if(err)s.notice=err;else g.tdMode='build';return true;}
 if(g.tdMode==='skill'){const err=TD.heroSkill(s,n);if(err)s.notice=err;else{g.tdMode='build';playCue('cast',true);}return true;}
 if(g.tdMode==='plan'){
  if(!TD.deploymentPlan(s,g.tdType,n)){g.tdCell=null;s.notice='Choose an empty build tile, off the enemy path.';return true;}
  g.tdCell=n;s.notice='Preview only. No gold spent.';return true;
 }
 if(s.pathSet.has(n))return true;
 if(TD.towerAt(s,n)){g.tdCell=n;s.notice='Guardian selected.';}else{const err=TD.place(s,g.tdType,n);g.tdCell=err?null:n;s.notice=err||'Guardian deployed.';}return true;}
 switch(d.tdAction){
 case 'coverage':g.tdCoverage=s.phase==='build'&&!g.tdCoverage;return true;
 case 'waveIntel':g.tdWaveIntel=s.phase==='build'&&!g.tdWaveIntel;return true;
 case 'plan':
  if(s.phase==='build'){g.tdMode=g.tdMode==='plan'?'build':'plan';g.tdCell=null;s.notice=g.tdMode==='plan'?'Preview placement before spending gold.':'Tap a free tile to deploy.';}
  return true;
 case 'suggestPlacement':{
  if(g.tdMode!=='plan')return true;
  const cell=Number(d.tdSuggest);
  if(!TD.placementSuggestions(s,g.tdType).some(p=>p.cell===cell))return true;
  g.tdCell=cell;s.notice='Suggested tile preview. No gold spent.';return true;
 }
 case 'deployPlan':{
  const p=currentPlan(g);
  if(!p?.affordable)return true;
  const err=TD.place(s,g.tdType,p.cell);s.notice=err||'Guardian deployed.';
  if(!err)g.tdMode='build';
  return true;
 }
 case 'retryCheckpoint':
  if(s.phase==='build'&&checkpointWarnings.has(s)){
   // The next render retries once. Keep focus if retry is still available.
   root.queueMicrotask?.(()=>(root.document?.querySelector('[data-td-action="retryCheckpoint"]')||
    root.document?.getElementById('td-battle-phase'))?.focus({preventScroll:true}));
  }
  return true;
 case 'wave':if(s.relicChoices.length&&!confirm('Start without choosing a relic?'))return true;g.tdMode='build';checkpoint(s);if(TD.startWave(s))playCue('wave',true);return true;
 case 'speed':s.speed=s.speed===3?1:s.speed+1;return true;
 case 'pause':if(s.phase==='wave'&&!battleHidden()){s.paused=!s.paused;autoPausedBattles.delete(s);}return true;
 case 'resumeAway':
  if(s.phase==='wave'&&s.paused&&autoPausedBattles.has(s)&&!battleHidden()){
   s.paused=false;autoPausedBattles.delete(s);restoreSettingFocus('#td-battle-phase');
  }
  return true;
 case 'moveHero':if(s.hero&&(s.phase==='build'||s.hero.moveCd<=0)){g.tdMode='move';g.tdCell=null;s.notice='Tap a cell to move the hero.';}return true;
 case 'heroSkill':if(s.hero&&s.phase==='wave'&&!s.paused&&s.hero.skillCd<=0){g.tdMode='skill';g.tdCell=null;s.notice='Tap an enemy group to unleash '+TD.HEROES[s.hero.type].skill+'.';}return true;
 case 'cancelTarget':g.tdMode='build';return true;
 case 'upgrade':s.notice=TD.upgrade(s,g.tdCell)||'Guardian upgraded!';return true;
 case 'sell':s.notice=TD.sell(s,g.tdCell)||'Guardian sold.';g.tdCell=null;return true;
 default:return false;}
}
// Read-only overview for the application profile; campaign and arcade remain separate.
function campaignOverview(){
 const p=progress(),saved=resume(),next=nextRealm(p,'normal');
 return {nextStory:next>=0?{name:TD.MAPS[next].name,chapter:next+1,waves:TD.MAPS[next].waves}:null,storyCleared:TD.MAPS.filter((_,i)=>!!p.records[i+':normal']).length,difficultyProgress:DIFFS.map(id=>({id,name:TD.DIFFICULTIES[id].name,cleared:TD.MAPS.filter((_,i)=>!!p.records[i+':'+id]).length})),cleared:TD.MAPS.filter((_,i)=>cleared(p,i)).length,total:TD.MAPS.length,originalCleared:TD.MAPS.slice(0,13).filter((_,i)=>cleared(p,i)).length,clockworkCleared:cleared(p,13)?1:0,archiveCleared:cleared(p,14)?1:0,frostspireCleared:cleared(p,15)?1:0,emberglassCleared:cleared(p,16)?1:0,prismforgeCleared:cleared(p,17)?1:0,dawnwatchCleared:cleared(p,18)?1:0,lunarglassCleared:cleared(p,19)?1:0,briarCleared:cleared(p,20)?1:0,abyssalCleared:cleared(p,21)?1:0,coralCleared:cleared(p,22)?1:0,opalCleared:cleared(p,23)?1:0,
  stars:TD.MAPS.reduce((sum,_,i)=>sum+DIFFS.reduce((n,d)=>n+Math.max(0,Math.min(3,Math.floor(Number(p.records[i+':'+d]?.stars)||0))),0),0),
  survival:Math.max(0,...DIFFS.map(d=>Math.floor(Number(p.survival?.[d])||0))),
  heroes:HERO_LIST.map(id=>({name:TD.HEROES[id].name,rank:rankOf(profile(p,id))})),
  saved:saved?{realm:saved.mode==='survival'?'Endless War':TD.MAPS[saved.map].name,wave:saved.wave+1}:null};
}
function trainingOverview(){
 const records=trainingRecords(true),entries=Object.keys(TD.PRACTICE_SCENARIOS).map(id=>({id,category:DRILL_GROUPS[id],best:records[id+':normal']}));
 const groups=['basics','tactics','bosses'].map(id=>{
  const all=entries.filter(e=>e.category===id),cleared=all.filter(e=>e.best);
  return {id,name:DRILL_CATEGORIES[id],total:all.length,cleared:cleared.length,perfect:cleared.filter(e=>e.best.lives===e.best.maxLives).length};
 });
 return {total:entries.length,cleared:entries.filter(e=>e.best).length,perfect:entries.filter(e=>e.best&&e.best.lives===e.best.maxLives).length,groups};
}
function bossTrialOverview(){
 return ['oracleTrial','sphinxTrial','reefTrial','abyssTrial','briarTrial','lunarTrial','solarTrial','prismforgeTrial','emberglassTrial','frostspireTrial','archiveTrial','clockworkTrial','astralTrial','mistTrial','sovereignTrial','mirrors','tempestTrial'].map(id=>{
  const best=trainingBest(id,'normal',true);
  return {id,name:TD.PRACTICE_SCENARIOS[id].name,best:best?Math.floor(100*best.lives/best.maxLives):null};
 });
}
function starterPracticeAvailable(){return !trainingBest('mixed','normal',true);}
function opalVanguardOverview(){const best=trainingBest('opalVanguard','normal',true);return {best:best?Math.floor(100*best.lives/best.maxLives):null};}
function opalEtchingOverview(){const best=trainingBest('opalEtching','normal',true);return {best:best?Math.floor(100*best.lives/best.maxLives):null};}
function beaconNetworkOverview(){const best=trainingBest('beaconNetwork','normal',true);return {best:best?Math.floor(100*best.lives/best.maxLives):null};}
function oathWatchOverview(){const best=trainingBest('oathWatch','normal',true);return {best:best?Math.floor(100*best.lives/best.maxLives):null};}
function riptideRunOverview(){const best=trainingBest('riptideRun','normal',true);return {best:best?Math.floor(100*best.lives/best.maxLives):null};}
function undertowRelayOverview(){const best=trainingBest('undertowRelay','normal',true);return {best:best?Math.floor(100*best.lives/best.maxLives):null};}
function briarGroveOverview(){const best=trainingBest('briarGrove','normal',true);return {best:best?Math.floor(100*best.lives/best.maxLives):null};}
function lotusRelayOverview(){const best=trainingBest('lotusRelay','normal',true);return {best:best?Math.floor(100*best.lives/best.maxLives):null};}
function moonwatchOverview(){const best=trainingBest('moonwatch','normal',true);return {best:best?Math.floor(100*best.lives/best.maxLives):null};}
function twilightForgeOverview(){const best=trainingBest('twilightForge','normal',true);return {best:best?Math.floor(100*best.lives/best.maxLives):null};}
function lastStandOverview(){const best=trainingBest('lastStand','normal',true);return {best:best?Math.floor(100*best.lives/best.maxLives):null};}
function glassworksOverview(){const best=trainingBest('glassworks','normal',true);return {best:best?Math.floor(100*best.lives/best.maxLives):null};}
function rimeForgeOverview(){const best=trainingBest('rimeForge','normal',true);return {best:best?Math.floor(100*best.lives/best.maxLives):null};}
function dailyOverview(){
 const d=todayDrill(),choice=TD.PRACTICE_SCENARIOS[d.scenario],best=dailyBest(d.day);
 return {day:d.day,name:choice.name,difficulty:TD.DIFFICULTIES[d.difficulty].name,
  best:best?Math.floor(100*best.lives/best.maxLives):null};
}
root.TowerUI={html,mount,stop,handle,focusMode,filterGuardianSearch,filterEnemySearch,filterRealmSearch,filterDrillSearch,filterRosterSearch,settle,progress,train,medals,unlocked,resume,campaignOverview,bossTrialOverview,trainingOverview,dailyOverview,rimeForgeOverview,starterPracticeAvailable,glassworksOverview,lastStandOverview,twilightForgeOverview,moonwatchOverview,lotusRelayOverview,briarGroveOverview,undertowRelayOverview,riptideRunOverview,oathWatchOverview,beaconNetworkOverview,opalEtchingOverview,opalVanguardOverview};
})(globalThis);
