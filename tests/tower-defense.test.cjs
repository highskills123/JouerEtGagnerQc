const test=require('node:test'),assert=require('node:assert/strict'),TD=require('../assets/web/tower-defense.js');
const finishWave=s=>{let n=0;while(s.phase==='wave'&&n++<40000)TD.step(s,.05);assert.ok(n<40000,'wave ends');};
const coverage=(s,c,r)=>{const p=TD.xy(c);return s.path.reduce((v,[x,y])=>v+(Math.hypot(p.x-x-.5,p.y-y-.5)<=r?1:0),0)};
function buy(s,type){
 const cells=Array.from({length:80},(_,i)=>i).filter(i=>!s.pathSet.has(i)&&!TD.towerAt(s,i)).sort((a,b)=>coverage(s,b,TD.TOWERS[type].range)-coverage(s,a,TD.TOWERS[type].range));
 return TD.place(s,type,cells[0]);
}
test('all twenty-five maps have contiguous paths and valid build cells',()=>{
 assert.equal(TD.MAPS.length,25);
 for(let m=0;m<TD.MAPS.length;m++){const s=TD.create(m);assert.equal(s.path[0][0],0);assert.equal(s.path.at(-1)[0],9);assert.equal(s.pathSet.size,s.path.length);for(let i=1;i<s.path.length;i++){const a=s.path[i-1],b=s.path[i];assert.equal(Math.abs(a[0]-b[0])+Math.abs(a[1]-b[1]),1);assert.ok(b[0]>=0&&b[0]<10&&b[1]>=0&&b[1]<8);}}assert.throws(()=>TD.create(99));
});
test('placement, upgrade, sell and gold never go negative',()=>{
 const s=TD.create(0),start=s.gold;assert.match(TD.place(s,'blade',20),/path/);assert.match(TD.place(s,'nope',0),/empty/);assert.equal(TD.place(s,'blade',0),'');assert.equal(s.gold,start-70);assert.match(TD.place(s,'blade',0),/already/);
 const t=TD.towerAt(s,0),before=TD.stats(t).damage;assert.equal(TD.upgrade(s,0),'');assert.ok(TD.stats(t).damage>before);assert.equal(TD.upgrade(s,0),'');assert.equal(t.level,3);assert.match(TD.upgrade(s,0),/Max/);
 const prev=s.gold,refund=Math.floor(t.spent*.6);assert.equal(TD.sell(s,0),'');assert.equal(s.gold,prev+refund);assert.equal(s.towers.length,0);assert.match(TD.sell(s,0),/Select/);
 s.gold=0;assert.match(TD.place(s,'frost',1),/Not enough/);assert.equal(s.gold,0);
});
test('pause freezes simulation; a base without towers loses',()=>{
 const s=TD.create();assert.equal(TD.startWave(s),true);assert.equal(TD.startWave(s),false);s.paused=true;for(let i=0;i<100;i++)TD.step(s,.05);assert.equal(s.elapsed,0);assert.equal(s.enemies.length,0);s.paused=false;
 while(s.phase==='wave'||s.phase==='build'){if(s.phase==='build')TD.startWave(s);finishWave(s);}
 assert.equal(s.phase,'lost');assert.equal(s.lives,0);assert.equal(s.kills,0);assert.equal(TD.startWave(s),false);assert.equal(TD.place(s,'blade',0),'Battle is over.');
});
test('frost applies slow and nova attacks grouped enemies',()=>{
 let s=TD.create();assert.equal(TD.place(s,'frost',21),'Choose an empty build tile, off the enemy path.');assert.equal(TD.place(s,'frost',11),'');TD.startWave(s);
 let slow=false;for(let i=0;i<250;i++){TD.step(s,.025);if(s.enemies.some(e=>e.slow>0)){slow=true;break;}}assert.ok(slow);
 s=TD.create();TD.place(s,'nova',11);TD.startWave(s);const a={id:80,type:'scout',hp:100,maxHp:100,progress:1,slow:0},b={id:81,type:'scout',hp:100,maxHp:100,progress:1.25,slow:0};s.enemies=[a,b];TD.step(s,.025);assert.ok(a.hp<100&&b.hp<100);
});
for(let map=0;map<3;map++)test('campaign '+map+' is winnable through all ten waves including boss',()=>{
 const s=TD.create(map);buy(s,'spirit');buy(s,'blade');buy(s,'blade');
 for(let wave=1;wave<=TD.WAVES;wave++){
  if(wave>1){if(s.gold>=105&&!s.towers.some(t=>t.type==='frost'))buy(s,'frost');if(s.gold>=155&&!s.towers.some(t=>t.type==='nova'))buy(s,'nova');
   for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
   while(s.gold>=125&&s.towers.length<18)if(buy(s,'spirit'))break;
  }
  assert.equal(TD.startWave(s),true);assert.equal(s.wave,wave);if(wave===10)assert.ok(s.spawnQueue.includes('boss'));finishWave(s);
  assert.ok(s.lives>0);assert.ok(s.gold>=0);assert.equal(s.phase,wave===10?'won':'build');
 }
 assert.ok(s.kills>100);assert.equal(TD.startWave(s),false);
});
test('ascension adds two paths, targeting, and levels 4 and 5',()=>{
 const s=TD.create(),cell=0;s.gold=1500;assert.equal(TD.place(s,'thunder',cell),'');assert.equal(TD.specialize(s,cell,'focus'),'Ascension unavailable.');TD.upgrade(s,cell);TD.upgrade(s,cell);
 const t=TD.towerAt(s,cell),before=TD.stats(t).damage;assert.equal(TD.maxLevel(t),3);assert.equal(TD.specialize(s,cell,'focus'),'');assert.ok(TD.stats(t).damage>before);assert.equal(TD.maxLevel(t),5);assert.equal(TD.specialize(s,cell,'spread'),'Ascension unavailable.');
 assert.equal(TD.upgrade(s,cell),'');assert.equal(TD.upgrade(s,cell),'');assert.equal(t.level,5);assert.match(TD.upgrade(s,cell),/Max/);assert.equal(TD.setTarget(s,cell,'strong'),true);assert.equal(t.target,'strong');assert.equal(TD.setTarget(s,cell,'invalid'),false);
});
test('hero movement, targeted skill, cooldown, XP and no false reward',()=>{
 const s=TD.create(0,{hero:'yuki'});assert.equal(TD.moveHero(s,20),'');assert.equal(s.hero.cell,20);assert.equal(TD.startWave(s),true);
 for(let i=0;i<60;i++)TD.step(s,.025);
 assert.ok(s.enemies.length>0);const e=s.enemies[0],p=TD.point(s,e),cell=Math.floor(p.y)*10+Math.floor(p.x);
 assert.equal(TD.heroSkill(s,cell),'');assert.ok(s.hero.skillCd>0);assert.match(TD.heroSkill(s,cell),/unavailable/);assert.equal(TD.moveHero(s,22),'');assert.match(TD.moveHero(s,23),/cooling/);
 assert.ok(s.enemies.some(x=>x.freeze>0||x.hp<=0));const cd=s.hero.skillCd;s.paused=true;TD.step(s,.1);assert.equal(s.hero.skillCd,cd);s.paused=false;TD.step(s,.05);assert.ok(s.hero.skillCd<cd);assert.ok(s.hero.xp>=0);
});
test('shield, armor, burn, chain and wave modifiers interact with battle',()=>{
 const s=TD.create(0);s.gold=800;TD.place(s,'flame',11);TD.place(s,'thunder',12);TD.startWave(s);
 s.enemies=[{id:50,type:'shield',hp:100,maxHp:100,shield:50,maxShield:50,progress:1,slow:0},{id:51,type:'armor',hp:100,maxHp:100,progress:1.3,slow:0},{id:52,type:'scout',hp:100,maxHp:100,progress:1.6,slow:0}];
 TD.step(s,.05);assert.ok(s.enemies[0].shield<50);assert.ok(s.enemies.some(e=>e.burn>0));assert.ok(s.enemies[1].hp<100||s.enemies[2].hp<100);assert.equal(TD.modifier(4,10).name,'SHADOW RUSH');assert.equal(TD.modifier(5,10).hp,1.2);
});
test('relics one choice per milestone, persistent upgrades and safe checkpoint roundtrip',()=>{
 const s=TD.create(0,{hero:'ren',talents:{power:2,wealth:2,sanctuary:1}});assert.equal(s.gold,285);assert.equal(s.maxLives,16);buy(s,'spirit');buy(s,'blade');
 for(let w=1;w<=3;w++){TD.startWave(s);finishWave(s);assert.equal(s.phase,'build');}
 assert.equal(s.relicChoices.length,3);const k=s.relicChoices[0];assert.equal(TD.chooseRelic(s,k),true);assert.equal(TD.chooseRelic(s,k),false);
 const v=TD.checkpoint(s),r=TD.restore(v);assert.equal(r.wave,3);assert.equal(r.gold,s.gold);assert.equal(r.hero.type,'ren');assert.deepEqual(r.relics,s.relics);assert.equal(r.towers.length,s.towers.length);assert.equal(TD.restore({...v,wave:99}),null);TD.startWave(r);assert.equal(TD.checkpoint(r),null);
});
function playNew(map,difficulty){
 const s=TD.create(map,{difficulty,hero:'ren',talents:{power:1,wealth:1,sanctuary:1}});buy(s,'spirit');buy(s,'blade');buy(s,'frost');
 for(let w=1;w<=s.totalWaves;w++){
  if(s.relicChoices.length)TD.chooseRelic(s,s.relicChoices.includes('fury')?'fury':s.relicChoices[0]);
  if(w>1){for(const type of ['frost','nova','thunder','flame'])if(!s.towers.some(t=>t.type===type)&&s.gold>=TD.TOWERS[type].cost)buy(s,type);
   for(const t of s.towers)if(t.level<5&&s.gold>=TD.upgradeCost(t)){if(t.level===3&&!t.spec)TD.specialize(s,t.cell,['nova','thunder'].includes(t.type)?'spread':'focus');TD.upgrade(s,t.cell);}
   while(s.gold>=125&&s.towers.length<25)if(buy(s,'spirit'))break;
  }
  assert.equal(TD.startWave(s),true);let n=0;while(s.phase==='wave'&&n++<40000){TD.step(s,.05);let e=s.enemies.find(e=>e.type==='boss')||s.enemies[0];if(e&&s.hero.skillCd<=0&&s.enemies.length>=3){let p=TD.point(s,e);TD.heroSkill(s,Math.floor(p.y)*10+Math.floor(p.x));}}
  assert.ok(n<40000);if(s.phase==='lost')break;
 }return s;
}
for(const map of [3,4,5])test('new campaign '+map+' is winnable with hero, relics and ascension',()=>{const s=playNew(map,'normal');assert.equal(s.phase,'won');assert.ok(s.lives>0);assert.equal(s.wave,s.totalWaves);assert.ok(s.hero.level>=3);assert.ok(s.relics.length>=3);});
test('elite and nightmare are challenging but winnable with an advanced strategy',()=>{for(const diff of ['hard','nightmare']){const s=playNew(5,diff);assert.equal(s.phase,'won');assert.ok(s.lives>0);assert.equal(s.difficulty,diff);}});

test('defeat styles distinguish spectral, armored, frozen and boss enemies without altering rewards',()=>{
 const s=TD.create(0,{hero:'akira'});
 TD.startWave(s);s.spawnQueue=[];s.spawnTimer=100;
 s.enemies=[
  {id:1,type:'phantom',hp:0,progress:0},
  {id:2,type:'armor',hp:0,progress:1},
  {id:3,type:'healer',hp:0,progress:2,freeze:1},
  {id:4,type:'healer',hp:0,progress:3},
  {id:5,type:'scout',hp:0,progress:4},
 ];
 const before=s.gold, expected=s.enemies.reduce((sum,e)=>sum+TD.ENEMIES[e.type].bounty,0);
 TD.step(s,.025);
 assert.deepEqual(s.effects.map(f=>f.style),['mist','shards','ice','runes','ember']);
 assert.ok(s.effects.every(f=>f.kind==='defeat'&&f.ttl>0));
 assert.equal(s.phase,'build');assert.equal(s.kills,5);assert.equal(s.hero.xp,20);
 assert.equal(s.gold,before+expected+48);
 const resumed=TD.restore(TD.checkpoint(s));
 assert.deepEqual(resumed.effects,[]);assert.equal(resumed.gold,s.gold);
});
test('boss finale takes one slot at the effect limit and does not delay simulation victory',()=>{
 const s=TD.create(0,{hero:'akira'});s.wave=s.totalWaves-1;TD.startWave(s);
 s.spawnQueue=[];s.spawnTimer=100;s.enemies=[{id:41,type:'boss',hp:0,progress:1,freeze:1}];
 s.effects=Array.from({length:160},()=>({kind:'number',ttl:1}));
 TD.step(s,.025);
 assert.equal(s.effects.length,160);
 assert.deepEqual(s.effects.slice(-1).map(f=>[f.style,f.ttl]),[['eclipse',.8]]);
 assert.equal(s.phase,'won');assert.equal(s.kills,1);assert.equal(s.hero.xp,40);
});

test('healer and boss priority honor range, fall back to first, and persist',()=>{
 const build=TD.create(0);
 assert.equal(TD.place(build,'blade',11),'');
 const unit=TD.towerAt(build,11);
 const enemy=(id,type,progress,hp=900)=>({id,type,progress,hp,maxHp:900,shield:0,maxShield:0,phase:0,healCd:50,freeze:0,burn:0});
 for(const type of ['healer','boss']){
  assert.equal(TD.setTarget(build,11,type),true);
  const s=TD.restore(TD.checkpoint(build));
  assert.equal(TD.towerAt(s,11).target,type);
  TD.startWave(s);s.spawnQueue=['scout'];s.spawnTimer=99;
  const lead=enemy(1,'scout',2),priority=enemy(2,type,.3),outOfRange=enemy(3,type,6);
  s.enemies=[lead,priority,outOfRange];TD.step(s,.025);
  assert.ok(priority.hp<900);assert.equal(outOfRange.hp,900);assert.equal(lead.hp,900);
  priority.hp=0;TD.towerAt(s,11).cooldown=0;TD.step(s,.025);
  assert.ok(lead.hp<900);assert.equal(outOfRange.hp,900);
 }
 assert.equal(TD.setTarget(build,11,'unknown'),false);
 const legacy=TD.checkpoint(build);legacy.towers[0].target='weak';
 assert.equal(TD.restore(legacy).towers[0].target,'weak');
 delete legacy.towers[0].target;
 assert.equal(TD.restore(legacy).towers[0].target,'first');
 assert.equal(unit.target,'boss');
});

test('deployment plan previews actual range and placement costs without mutating state',()=>{
 const s=TD.create(0);
 s.relics=['reach'];const before=TD.checkpoint(s);
 const p=TD.deploymentPlan(s,'blade',11);
 assert.equal(p.range,TD.stats({type:'blade',level:1},s).range);
 assert.deepEqual(p.covered,s.path.filter(([x,y])=>Math.hypot(p.origin.x-x-.5,p.origin.y-y-.5)<=p.range));
 assert.deepEqual(TD.checkpoint(s),before);
 assert.equal(TD.deploymentPlan(s,'blade',null),null);
 assert.equal(TD.deploymentPlan(s,'__proto__',11),null);
 assert.equal(TD.deploymentPlan(s,'blade',20),null);
 s.gold=p.cost-1;
 assert.equal(TD.deploymentPlan(s,'blade',11).affordable,false);
 s.gold=p.cost;
 assert.equal(TD.place(s,'blade',11),'');assert.equal(s.gold,0);
 assert.equal(TD.deploymentPlan(s,'blade',11),null);
 TD.startWave(s);assert.equal(TD.deploymentPlan(s,'blade',12),null);
});

test('hero skill coverage matches actual hits for all heroes without spending cooldown',()=>{
 for(const hero of Object.keys(TD.HEROES)){
  const s=TD.create(0,{hero});
  assert.equal(TD.heroSkillArea(s),null);
  TD.startWave(s);
  s.enemies=[0,1.7,4.6,8.3,10].map((progress,id)=>({id,type:'scout',hp:id===4?0:1000,maxHp:1000,progress}));
  const grid=TD.heroSkillArea(s);
  assert.equal(s.hero.skillCd,0);
  for(let cell=0;cell<grid.length;cell++){
   const cast=structuredClone(s);
   const error=TD.heroSkill(cast,cell);
   assert.equal(cast.enemies.filter((e,i)=>e.hp<s.enemies[i].hp).length,grid[cell],hero+' '+cell);
   assert.equal(!error,grid[cell]>0);
   assert.equal(cast.hero.skillCd>0,grid[cell]>0);
  }
  s.paused=true;assert.equal(TD.heroSkillArea(s),null);
 }
});

test('wave reconnaissance uses the same starting health and shield as the wave queue',()=>{
 const cases=[{map:0,wave:1},{map:5,wave:5,difficulty:'hard'},{map:5,wave:15,difficulty:'nightmare'},{map:0,wave:20,mode:'survival'}];
 for(const {map,wave,...opts} of cases){
  const s=TD.create(map,opts);s.wave=wave-1;
  const before=TD.checkpoint(s),intel=TD.waveIntel(s);
  assert.equal(intel.wave,wave);assert.equal(intel.total,TD.waveQueue(wave,map,s.mode).length);
  assert.deepEqual(TD.checkpoint(s),before);
  assert.ok(TD.startWave(s));assert.equal(TD.waveIntel(s),null);
  for(const {type,hp,shield,count} of intel.groups){
   assert.equal(s.spawnQueue.filter(k=>k===type).length,count);
   const clone=structuredClone(s);clone.spawnQueue=[type];clone.spawnTimer=0;
   TD.step(clone,.025);
   assert.equal(clone.enemies[0].maxHp,hp);assert.equal(clone.enemies[0].maxShield,shield);
  }
 }
});

test('Stormfall marks survivors and only buffs guardian damage, without stacking or persisting',()=>{
 const s=TD.create(0,{hero:'ren'});
 TD.place(s,'blade',11);TD.startWave(s);
 s.hero.cooldown=99;s.spawnTimer=99;
 const e={id:80,type:'scout',progress:1,hp:1000,maxHp:1000,shield:0};
 s.enemies=[e];assert.equal(TD.heroSkill(s,21),'');
 assert.equal(e.hp,845);assert.equal(e.stormMark,4);
 s.hero.skillCd=0;assert.equal(TD.heroSkill(s,21),'');assert.equal(e.stormMark,4);
 const start=e.hp;
 TD.step(s,.025);assert.ok(Math.abs((start-e.hp)-TD.TOWERS.blade.damage*1.15)<1e-9);
 assert.ok(e.stormMark<4);
 s.towers[0].cooldown=99;
 e.freeze=99;
 for(let i=0;i<41;i++)TD.step(s,.1);
 assert.equal(e.stormMark,0);
 const later=e.hp;s.towers[0].cooldown=0;TD.step(s,.025);
 assert.equal(later-e.hp,TD.TOWERS.blade.damage);
 const other=TD.create(0,{hero:'yuki'});TD.startWave(other);other.enemies=[{...e,hp:1000}];
 assert.equal(TD.heroSkill(other,21),'');assert.equal(other.enemies[0].stormMark,0);
});

test('Frozen Realm shatters once per surviving enemy before thaw, preserving the original freeze',()=>{
 const s=TD.create(0,{hero:'yuki'});
 TD.place(s,'blade',11);TD.startWave(s);s.spawnTimer=99;s.hero.cooldown=99;
 const e={id:81,type:'scout',progress:1,hp:1000,maxHp:1000,shield:0};
 s.enemies=[e];assert.equal(TD.heroSkill(s,21),'');
 assert.equal(e.hp,920);assert.equal(e.freeze,2.8);assert.equal(e.frostSigil,true);
 TD.step(s,.025);assert.equal(e.hp,920-21*1.25);assert.equal(e.frostSigil,false);assert.ok(e.freeze>0);
 const after=e.hp;s.towers[0].cooldown=0;TD.step(s,.025);assert.equal(after-e.hp,21);
 e.freeze=.01;e.frostSigil=true;s.towers[0].cooldown=99;TD.step(s,.025);
 assert.equal(e.freeze,0);assert.equal(e.frostSigil,false);
});

test('Dragon Slash embers burst only on a direct guardian hit near up to three enemies',()=>{
 const s=TD.create(0,{hero:'akira'});
 TD.place(s,'blade',11);TD.startWave(s);s.spawnTimer=99;s.hero.cooldown=99;
 const make=(id,progress)=>({id,type:'scout',progress,hp:1000,maxHp:1000,shield:0});
 const main=make(41,1.75),others=[1.6,1.4,1.2,.95,.1].map((n,i)=>make(44+i,n));
 s.enemies=[main,...others];assert.equal(TD.heroSkill(s,21),'');assert.equal(main.hp,880);
 assert.ok(s.enemies.every(e=>e.dragonEmber===4));
 TD.step(s,.025);const first=others.map(e=>e.hp);
 assert.equal(main.dragonEmber,0);assert.equal(first.filter(hp=>hp<860).length,3);
 assert.ok(others.every(e=>e.dragonEmber>0));
 assert.equal(s.effects.filter(f=>f.kind==='emberSplash').length,1);
 s.towers[0].cooldown=0;TD.step(s,.025);
 assert.equal(s.effects.filter(f=>f.kind==='emberSplash').length,1);
 const isolated=make(100,1.75);isolated.dragonEmber=4;s.enemies=[isolated];
 s.towers[0].cooldown=0;TD.step(s,.025);
 assert.ok(isolated.dragonEmber>0);assert.ok(isolated.dragonEmber<4);
});

test('Eclipse Ward telegraphs a one-time shield and pauses with combat',()=>{
 const s=TD.create(0,{hero:"akira"});TD.startWave(s);s.spawnTimer=99;s.hero.cooldown=99;
 const boss={id:100,type:'boss',progress:1,hp:210,maxHp:1000,shield:0,maxShield:0,phase:1};
 s.enemies=[boss];TD.step(s,.025);
 assert.equal(boss.eclipseCharge,3);assert.equal(boss.shield,80);
 s.paused=true;TD.step(s,.1);assert.equal(boss.eclipseCharge,3);s.paused=false;
 for(let i=0;i<31;i++)TD.step(s,.1);
 assert.equal(boss.eclipseCharge,0);assert.equal(boss.shield,180);
 assert.equal(boss.maxShield,180);
 for(let i=0;i<32;i++)TD.step(s,.1);
 assert.equal(boss.shield,180);
});

test('each hero can interrupt Eclipse Ward only by hitting the boss',()=>{
 for(const hero of Object.keys(TD.HEROES)){
  const s=TD.create(0,{hero});TD.startWave(s);s.spawnTimer=99;s.hero.cooldown=99;
  const boss={id:100,type:'boss',progress:1,hp:210,maxHp:1000,shield:0,maxShield:0,phase:1};
  s.enemies=[boss];TD.step(s,.025);
  assert.ok(TD.heroSkill(s,79));assert.equal(boss.eclipseCharge,3);
  assert.equal(TD.heroSkill(s,21),'');assert.equal(boss.eclipseCharge,0);
  assert.match(s.notice,/interrupted/);
  const shield=boss.shield;
  for(let i=0;i<31;i++)TD.step(s,.1);
  assert.equal(boss.shield,shield);
 }
});

test('wave report separates combat rewards from guardian sales and stays out of checkpoints',()=>{
 const s=TD.create(0);
 TD.place(s,'blade',11);TD.startWave(s);s.spawnQueue=[];
 s.enemies=[
  {id:8,type:'scout',hp:0,maxHp:110,progress:1},
  {id:9,type:'swift',hp:100,maxHp:100,progress:s.path.length-1}
 ];
 const gold=s.gold;
 assert.equal(TD.sell(s,11),'');const sale=s.gold-gold;
 TD.step(s,.1);
 assert.equal(s.phase,'build');
 assert.deepEqual(s.waveReport,{wave:1,kills:1,livesLost:1,seconds:0,bounty:TD.ENEMIES.scout.bounty,bonus:48});
 assert.equal(s.gold-gold-sale,s.waveReport.bounty+48);
 assert.ok(!Object.hasOwn(TD.checkpoint(s),'waveReport'));
 assert.ok(TD.restore(TD.checkpoint(s)));
 TD.startWave(s);assert.equal(s.waveReport,null);
});

test('last wave report keeps the correct lives lost and excludes nonexistent clear bonuses',()=>{
 for(const outcome of ['won','lost']){
  const s=TD.create(0);s.wave=s.totalWaves-1;s.lives=1;TD.startWave(s);s.spawnQueue=[];
  s.enemies=[{id:8,type:'scout',hp:outcome==='won'?0:100,maxHp:110,progress:s.path.length-1}];
  TD.step(s,.1);
  assert.equal(s.phase,outcome);assert.equal(s.waveReport.wave,s.totalWaves);
  assert.equal(s.waveReport.livesLost,outcome==='lost'?1:0);
  assert.equal(s.waveReport.bonus,0);
 }
});

test('route coverage uses live ranges including ascension and relics without modifying the save',()=>{
 for(let map=0;map<TD.MAPS.length;map++){
  const s=TD.create(map);s.gold=1000;
  const cell=Array.from({length:80},(_,n)=>n).find(n=>!s.pathSet.has(n));
  assert.ok(TD.routeCoverage(s).every(x=>x.count===0));
  TD.place(s,'blade',cell);
  s.towers[0].level=4;s.towers[0].spec='spread';s.relics.push('reach');
  const range=TD.stats(s.towers[0],s).range,origin=TD.xy(cell),before=TD.checkpoint(s);
  assert.deepEqual(TD.routeCoverage(s),s.path.map(([x,y])=>({cell:y*TD.COLS+x,count:Number(Math.hypot(x+.5-origin.x,y+.5-origin.y)<=range)})));
  assert.deepEqual(TD.checkpoint(s),before);
  TD.sell(s,cell);assert.ok(TD.routeCoverage(s).every(x=>x.count===0));
 }
});

test('placement suggestions prefer new coverage across all maps without spending gold',()=>{
 for(let map=0;map<TD.MAPS.length;map++){
  const s=TD.create(map);
  const first=TD.placementSuggestions(s,'blade')[0];
  assert.ok(first.newTiles>0&&first.total===first.newTiles);
  assert.equal(TD.place(s,'blade',first.cell),'');
  const covered=new Set(TD.routeCoverage(s).filter(t=>t.count).map(t=>t.cell));
  const score=plan=>plan.covered.filter(([x,y])=>!covered.has(y*TD.COLS+x)).length;
  const best=Math.max(...Array.from({length:TD.COLS*TD.ROWS},(_,i)=>TD.deploymentPlan(s,'blade',i)).filter(Boolean).map(score));
  const before=TD.checkpoint(s),suggestions=TD.placementSuggestions(s,'blade');
  assert.equal(suggestions.length,3);
  assert.equal(suggestions[0].newTiles,best);
  assert.equal(new Set(suggestions.map(x=>x.cell)).size,3);
  for(const {cell,newTiles,total} of suggestions){const p=TD.deploymentPlan(s,'blade',cell);assert.equal(newTiles,score(p));assert.equal(total,p.covered.length);}
  assert.deepEqual(TD.checkpoint(s),before);
  assert.deepEqual(TD.placementSuggestions(s,'__proto__'),[]);
  TD.startWave(s);assert.deepEqual(TD.placementSuggestions(s,'blade'),[]);
 }
});

test('Sakura perches add range in planning, checkpoints, and live combat only on marked cells',()=>{
 const s=TD.create(0),cell=44,normal=45;
 assert.equal(TD.buildTerrainAt(s,cell)?.name,'Sakura Perch');
 assert.equal(TD.buildTerrainAt(s,normal),null);
 assert.equal(TD.MAPS[0].buildTerrain.cells.filter(i=>s.pathSet.has(i)).length,0);
 const base=TD.TOWERS.blade.range;
 assert.equal(TD.deploymentPlan(s,'blade',cell).range,base+.35);
 assert.equal(TD.deploymentPlan(s,'blade',normal).range,base);
 assert.equal(TD.buildTerrainAt(TD.create(1),cell),null);
 TD.place(s,'blade',cell);
 const saved=TD.restore(TD.checkpoint(s));assert.equal(TD.stats(saved.towers[0],saved).range,base+.35);
 const target=s.path.findIndex(([x,y])=>x===6&&y===4);
 assert.equal(TD.routeCoverage(s).find(x=>x.cell===46).count,1);
 TD.startWave(s);s.spawnTimer=99;
 s.enemies=[{id:91,type:'scout',progress:target,hp:100,maxHp:100}];
 TD.step(s,.025);assert.equal(s.enemies[0].hp,79);
});

test('Moon Lanterns shorten attack cooldown using the same stats in battle and planning',()=>{
 const s=TD.create(1),cell=23,normal=22;
 assert.ok(TD.MAPS[1].buildTerrain.cells.every(i=>!s.pathSet.has(i)));
 assert.equal(TD.buildTerrainAt(s,cell)?.name,'Moon Lantern');
 assert.equal(TD.buildTerrainAt(TD.create(6),cell),null);
 const normalPlan=TD.deploymentPlan(s,'blade',normal),lantern=TD.deploymentPlan(s,'blade',cell);
 assert.equal(lantern.range,normalPlan.range);
 assert.equal(lantern.interval,normalPlan.interval*.85);
 s.relics.push('haste');
 const expected=TD.TOWERS.blade.interval*.88*.85;
 assert.equal(TD.deploymentPlan(s,'blade',cell).interval,expected);
 TD.place(s,'blade',cell);
 TD.startWave(s);s.spawnTimer=99;
 s.enemies=[{id:20,type:'scout',progress:5,hp:100,maxHp:100}];
 TD.step(s,.025);
 assert.equal(s.enemies[0].hp,79);
 assert.equal(s.towers[0].cooldown,expected);
 for(let i=0;i<18;i++)TD.step(s,.025);
 assert.equal(s.enemies[0].hp,58);
});

test('Crimson Current accelerates enemies only within its marked route segment, preserving freeze',()=>{
 const s=TD.create(2);
 assert.ok(TD.MAPS[2].pathTerrain.cells.every(i=>s.pathSet.has(i)));
 assert.equal(TD.pathTerrainAt(s,25)?.name,'Crimson Current');
 assert.equal(TD.pathTerrainAt(TD.create(7),25),null);
 TD.startWave(s);s.spawnTimer=99;
 const mark=s.path.findIndex(([x,y])=>x===5&&y===2);
 const scout=(id,progress,freeze=0)=>({id,type:'scout',progress,hp:100,maxHp:100,freeze});
 const normal=scout(90,mark-1),rush=scout(91,mark),frozen=scout(92,mark,1);
 const last=scout(93,mark+2+.99);
 s.enemies=[normal,rush,frozen,last];TD.step(s,.025);
 assert.ok(Math.abs((rush.progress-mark)/(normal.progress-(mark-1))-1.18)<1e-9);
 assert.ok(Math.abs((frozen.progress-mark)/(rush.progress-mark)-.05)<1e-9);
 const old=last.progress;assert.ok(old>mark+3);
 TD.step(s,.025);
 assert.ok(Math.abs((last.progress-old)-TD.ENEMIES.scout.speed*.025)<1e-9);
});

test('Frozen Peaks thaw vents remove only terrain slow resistance on the marked segment',()=>{
 const s=TD.create(3);
 assert.ok(TD.MAPS[3].pathTerrain.cells.every(i=>s.pathSet.has(i)));
 assert.equal(TD.pathTerrainAt(s,22)?.name,'Thaw Vents');
 assert.equal(TD.pathTerrainAt(TD.create(9),22),null);
 TD.startWave(s);s.spawnTimer=99;
 const i=s.path.findIndex(([x,y])=>x===2&&y===2);
 const samples=[
  {progress:i-1,type:'scout',slow:2,mult:.58+.45*.42},
  {progress:i,type:'scout',slow:2,mult:.58},
  {progress:i,type:'phantom',slow:2,mult:.58+.85*.42},
  {progress:i,type:'scout',slow:0,freeze:1,mult:.05}
 ];
 s.enemies=samples.map((e,n)=>({...e,id:40+n,hp:100,maxHp:100}));
 TD.step(s,.025);
 samples.forEach(({progress,type,mult},n)=>{
  assert.ok(Math.abs(s.enemies[n].progress-progress-TD.ENEMIES[type].speed*mult*.025)<1e-9);
 });
});

test('Spirit Forest burn suspends terrain regen only until the last burn tick, not Shaman healing',()=>{
 for(const map of [4,8]){
  const s=TD.create(map);TD.startWave(s);s.spawnTimer=99;
  const burning={id:91,type:'scout',hp:50,maxHp:100,progress:1,burn:.025,burnDps:10};
  const other={id:92,type:'scout',hp:50,maxHp:100,progress:1.1};
  const shaman={id:93,type:'healer',hp:100,maxHp:100,progress:1.2,healCd:0};
  s.enemies=[burning,other,shaman];
  TD.step(s,.025);
  const damage=10*.025*(1-(TD.ENEMIES.scout.armor||0)*.2),regen=100*.009*.025;
  assert.ok(Math.abs(burning.hp-(58-damage+(map===4?0:regen)))<1e-9);
  assert.ok(Math.abs(other.hp-(58+regen))<1e-9);
  const after=burning.hp;
  TD.step(s,.025);
  assert.ok(Math.abs(burning.hp-after-regen)<1e-9);
 }
});

test('Wardbreaker Seals boost shield damage without amplifying health damage',()=>{
 const s=TD.create(5);
 assert.equal(TD.buildTerrainAt(s,24)?.name,'Wardbreaker Seal');
 assert.ok(TD.MAPS[5].buildTerrain.cells.every(i=>!s.pathSet.has(i)));
 assert.equal(TD.buildTerrainAt(TD.create(11),24),null);
 TD.place(s,'blade',24);TD.startWave(s);s.spawnTimer=99;
 const e={id:80,type:'shield',progress:4,hp:100,maxHp:100,shield:50};
 s.enemies=[e];
 TD.step(s,.025);assert.equal(e.shield,23.75);assert.equal(e.hp,100);
 s.towers[0].cooldown=0;e.shield=10;
 TD.step(s,.025);assert.equal(e.shield,0);assert.equal(e.hp,87); // 10 shield uses 8 of the normal 21 hit.
 s.towers[0].cooldown=0;
 TD.step(s,.025);assert.equal(e.hp,66);
});

test('hero mastery stats match equipped heroes in real combat',()=>{
 for(const hero of Object.keys(TD.HEROES)){
  const s=TD.create(0,{hero,rank:7,gear:3,loot:7,skills:{attack:2,magic:2,support:2}});
  s.relics.push('hero');TD.startWave(s);s.spawnTimer=99;s.hero.cell=21;
  const stats=TD.heroCombatStats(s.hero,s);
  const old=TD.heroCombatStats({...s.hero,skills:{attack:1,magic:1,support:1}},s);
  assert.ok(stats.attackDamage>old.attackDamage&&stats.skillDamage>old.skillDamage&&stats.skillCooldown<old.skillCooldown);
  const e={id:100,type:'scout',progress:1,hp:1000,maxHp:1000};
  s.enemies=[e];
  assert.equal(TD.heroSkill(s,21),'');
  assert.ok(Math.abs(1000-e.hp-stats.skillDamage)<1e-9);
  assert.equal(s.hero.skillCd,stats.skillCooldown);
  const later=e.hp;e.burn=0;e.burnDps=0;
  TD.step(s,.025);
  assert.ok(Math.abs(later-e.hp-stats.attackDamage)<1e-9);
 }
});

test('permanent hero progress follows existing XP thresholds and rank cap',()=>{
 assert.deepEqual(TD.heroRankProgress(0),{xp:0,rank:1,start:0,target:100,remaining:100});
 assert.deepEqual(TD.heroRankProgress(99),{xp:99,rank:1,start:0,target:100,remaining:1});
 assert.deepEqual(TD.heroRankProgress(100),{xp:100,rank:2,start:100,target:400,remaining:300});
 assert.deepEqual(TD.heroRankProgress(110),{xp:110,rank:2,start:100,target:400,remaining:290});
 assert.equal(TD.heroRankProgress(36099).rank,19);
 assert.deepEqual(TD.heroRankProgress(36100),{xp:36100,rank:20,start:36100,target:null,remaining:0});
});

test('practice runs use a fixed three-wave queue and never serialize over a campaign',()=>{
 const s=TD.create(0,{hero:'akira',mode:'practice'});
 assert.equal(s.totalWaves,3);
 assert.equal(s.gold,500);
 assert.equal(TD.checkpoint(s),null);
 assert.equal(TD.restore({...TD.checkpoint(TD.create(0)),mode:'practice'}),null);
 for(let i=0;i<3;i++){
  const intel=TD.waveIntel(s);
  assert.equal(intel.groups.some(g=>g.type==='boss'),i===2);
  assert.ok(TD.startWave(s));s.spawnQueue=[];
  TD.step(s,.025);
 }
 assert.equal(s.phase,'won');
});

test('drills use their own maps, budgets and reconnaissance without campaign side effects',()=>{
 for(const [scenario,choice] of Object.entries(TD.PRACTICE_SCENARIOS)){
  const s=TD.create(choice.map,{mode:'practice',scenario});
  assert.equal(s.gold,choice.gold);
  const preview=TD.waveIntel(s);
  assert.equal(preview.total,choice.waves[0].length);
  assert.ok(TD.startWave(s));
  assert.deepEqual(s.spawnQueue,choice.waves[0]);
  s.spawnQueue.pop();
  assert.equal(TD.waveQueue(1,s.map,s.mode,s.scenario).length,preview.total);
 }
});

test('fixed practice kit ignores campaign bonuses and uses the drill map and hero',()=>{
 for(const [scenario,choice] of Object.entries(TD.PRACTICE_SCENARIOS)){
  const base=TD.create(choice.map,{mode:'practice',scenario,difficulty:'hard',hero:choice.hero});
  const fixed=TD.create(11,{mode:'practice',scenario,difficulty:'hard',fixedKit:true,hero:'akira',
   rank:20,gear:4,loot:15,talents:{power:3,sanctuary:3,wealth:3},skills:{attack:5,magic:5,support:5}});
  assert.deepEqual(fixed,{...base,fixedKit:true});
  assert.equal(TD.checkpoint(fixed),null);
 }
 const campaign=TD.create(0,{fixedKit:true,hero:'akira',rank:10,gear:3});
 assert.equal(campaign.hero.rank,10);
 assert.equal(campaign.hero.gear,3);
});

test('Three Lanterns prevents a fourth guardian in build and combat without charging gold',()=>{
 const make=(mode='practice',scenario='lanterns')=>TD.create(1,{mode,scenario,hero:'akira'});
 const s=make(),cells=[23,46,52,53];
 assert.equal(TD.guardianLimit(s),3);
 for(const c of cells.slice(0,3))assert.equal(TD.place(s,'blade',c),'');
 const gold=s.gold;
 assert.match(TD.place(s,'blade',53),/limit reached/);
 assert.equal(s.gold,gold);
 assert.ok(TD.deploymentPlan(s,'blade',53));
 assert.equal(TD.upgrade(s,23),'');
 assert.ok(TD.startWave(s));
 assert.match(TD.place(s,'blade',53),/limit reached/);
 assert.equal(TD.sell(s,23),'');
 assert.equal(TD.place(s,'blade',53),'');
 assert.equal(s.towers.length,3);
 for(const other of [make('campaign'),make('practice','mixed')]){
  assert.equal(TD.guardianLimit(other),null);
  assert.ok(cells.every(c=>!TD.place(other,'blade',c)));
 }
});

test('a fixed-kit Three Lanterns formation clears all three Story waves with intact shrine',()=>{
 const s=TD.create(1,{mode:'practice',scenario:'lanterns',fixedKit:true});
 const cells=[23,46,52];
 for(const [i,type] of ['spirit','thunder','flame'].entries())assert.equal(TD.place(s,type,cells[i]),'');
 const upgrade=()=>{for(const cell of [46,52,23])TD.upgrade(s,cell);};
 upgrade();
 for(let wave=1;wave<=3;wave++){
  if(s.relicChoices.length)TD.chooseRelic(s,s.relicChoices[0]);
  upgrade();
  assert.ok(TD.startWave(s));
  for(let tick=0;tick<15000&&s.phase==='wave';tick++){
   const target=s.hero.skillCd<=0&&s.enemies.find(e=>!e.dead);
   if(target)TD.heroSkill(s,Math.floor(target.y)*TD.COLS+Math.floor(target.x));
   TD.step(s,.025);
  }
 }
 assert.equal(s.phase,'won');
 assert.equal(s.lives,s.maxLives);
 assert.equal(s.towers.length,3);
});

test('practice bonus goals count real escapes, sentinel defeats and sales without replacing victory',()=>{
 const make=scenario=>TD.create(TD.PRACTICE_SCENARIOS[scenario].map,{mode:'practice',scenario});
 const rush=make('rush');
 assert.equal(TD.practiceObjective(rush).complete,false);
 TD.startWave(rush);rush.spawnTimer=99;
 rush.enemies=[{id:1,type:'swift',hp:100,maxHp:100,progress:rush.path.length-1}];
 TD.step(rush,.025);
 assert.equal(TD.practiceObjective(rush).detail,'1 escaped in wave 1');
 rush.phase='won';assert.equal(TD.practiceObjective(rush).complete,false);
 const shields=make('shields');TD.startWave(shields);shields.spawnTimer=99;
 const n=TD.PRACTICE_SCENARIOS.shields.waves.flat().filter(x=>x==='shield').length;
 shields.enemies=Array.from({length:n},(_,i)=>({id:i,type:'shield',hp:0,maxHp:100,progress:1}));
 TD.step(shields,.025);assert.equal(TD.practiceObjective(shields).detail,n+'/'+n+' Sentinels defeated');
 assert.equal(TD.practiceObjective(shields).complete,false);
 shields.phase='won';assert.equal(TD.practiceObjective(shields).complete,true);
 const s=make('lanterns');assert.notEqual(TD.sell(s,23),'');assert.equal(s.practiceStats.sales,0);
 assert.equal(TD.place(s,'blade',23),'');assert.equal(TD.sell(s,23),'');s.phase='won';
 assert.equal(TD.practiceObjective(s).complete,false);
 const mixed=make('mixed');mixed.phase='won';mixed.lives=12;
 assert.equal(TD.practiceObjective(mixed).complete,true);mixed.lives=11;
 assert.equal(TD.practiceObjective(mixed).complete,false);
 assert.equal(TD.practiceObjective(TD.create(0)),null);
});

test('practice recap stores genuine completed and failed waves, isolated from other battles',()=>{
 const s=TD.create(0,{mode:'practice'});
 assert.equal(s.practiceReports.length,0);
 TD.startWave(s);s.spawnQueue=[];
 s.enemies=[{id:1,type:'scout',hp:0,maxHp:100,progress:1}];
 TD.step(s,.025);
 assert.equal(s.practiceReports.length,1);
 const first=structuredClone(s.practiceReports[0]);
 assert.deepEqual(first,{wave:1,kills:1,livesLost:0,seconds:0,bounty:12,bonus:48,cleared:true});
 TD.startWave(s);s.spawnQueue=[];
 s.enemies=Array.from({length:15},(_,i)=>({id:i,type:'scout',hp:100,maxHp:100,progress:s.path.length-1}));
 TD.step(s,.025);
 assert.equal(s.phase,'lost');
 assert.deepEqual(s.practiceReports,[first,{wave:2,kills:0,livesLost:15,seconds:0,bounty:0,bonus:0,cleared:false}]);
 assert.equal(TD.checkpoint(s),null);
 const c=TD.create(0);assert.equal(c.practiceReports,undefined);
});

test('Emberwood Purge is winnable with its fixed kit and verifies all seven Shaman defeats',()=>{
 const s=TD.create(4,{mode:'practice',scenario:'forest',fixedKit:true});
 assert.equal(TD.MAPS[s.map].burnStopsRegen,true);
 for(const [i,cell] of [35,45,55,34,44].entries())
  assert.equal(TD.place(s,i%2?'flame':'spirit',cell),'');
 for(let wave=1;wave<=3;wave++){
  for(const tower of s.towers)TD.upgrade(s,tower.cell);
  assert.ok(TD.startWave(s));
  for(let n=0;n<15000&&s.phase==='wave';n++){
   const target=s.hero.skillCd<=0&&s.enemies.find(e=>e.hp>0);
   if(target){const pos=TD.point(s,target);TD.heroSkill(s,Math.floor(pos.y)*TD.COLS+Math.floor(pos.x));}
   TD.step(s,.025);
  }
 }
 assert.equal(s.phase,'won');
 assert.equal(s.lives,s.maxLives);
 assert.deepEqual(TD.practiceObjective(s),{
  label:'Win and defeat all 7 Shamans.',detail:'7/7 Shamans defeated',complete:true
 });
 assert.equal(TD.checkpoint(s),null);
});

test('serialized checkpoint ignores ephemeral notices and restores the same formation as legacy',()=>{
 const s=TD.create(0,{hero:'akira'});TD.place(s,'blade',11);
 const legacy=TD.checkpoint(s), first=TD.checkpointJSON(s);
 s.notice='Choose a guardian';
 assert.equal(TD.checkpointJSON(s),first);
 assert.equal(s.notice,'Choose a guardian');
 assert.deepEqual(TD.restore(JSON.parse(first)),TD.restore(legacy));
 assert.equal(TD.checkpointJSON(TD.create(0,{mode:'practice'})),null);
 TD.startWave(s);assert.equal(TD.checkpointJSON(s),null);
});

test('restore validates critical battle state while preserving older towers and targets',()=>{
 const s=TD.create(0,{hero:'akira'});TD.place(s,'blade',11);TD.place(s,'frost',12);
 const saved=TD.checkpoint(s);
 for(const edit of [
  v=>{v.mode='unknown'},v=>{v.difficulty='unknown'},v=>{v.hero.type='unknown'},
  v=>{v.towers[0].type='unknown'},v=>{v.towers[1].cell=v.towers[0].cell},
  v=>{v.towers[1].id=v.towers[0].id},v=>{v.towers[0].id=null},
  v=>{v.towers[0].spec='unknown'},v=>{v.towers[0].level=4}
 ]){
  const v=structuredClone(saved);edit(v);assert.equal(TD.restore(v),null);
 }
 const old=structuredClone(saved);delete old.towers[0].id;delete old.towers[0].target;
 old.hero.xp=Infinity;old.kills='wrong';old.elapsed=NaN;
 const restored=TD.restore(old);
 assert.equal(restored.towers[0].target,'first');
 assert.equal(new Set(restored.towers.map(t=>t.id)).size,2);
 assert.equal(restored.hero.xp,0);
 assert.equal(restored.kills,0);
 assert.equal(restored.elapsed,0);
 assert.ok(TD.startWave(restored));TD.step(restored,.025);
});

test('Lantern Wardens debut in later waves and preserve existing drill rosters',()=>{
 assert.equal(TD.waveQueue(7,4).length,TD.waveQueue(7,3).length);
 assert.equal(TD.waveQueue(7,4).filter(type=>type==='warden').length,1);
 assert.equal(TD.waveQueue(10,11).filter(type=>type==='warden').length,1);
 assert.equal(TD.waveQueue(6,4).includes('warden'),false);
 assert.equal(TD.waveQueue(9,0,'survival').includes('warden'),true);
 for(const [scenario,{waves}] of Object.entries(TD.PRACTICE_SCENARIOS))
  waves.forEach((wave,i)=>assert.deepEqual(TD.waveQueue(i+1,4,'practice',scenario),wave));
});
test('Lantern wards reduce ordinary attacks only while a living, unfrozen source is nearby',()=>{
 const hit=(extra=[],hero='akira',type='scout')=>{
  const s=TD.create(0,{hero});TD.startWave(s);
  const [x,y]=s.path[1],cell=y*TD.COLS+x;
  const target={type,hp:1000,progress:1};
  s.enemies=[target,...extra];
  assert.equal(TD.heroSkill(s,cell),'');
  return 1000-target.hp;
 };
 const w={type:'warden',hp:1000,progress:1.4};
 assert.equal(hit([w,{...w}]),hit()*0.7);
 assert.equal(hit([{...w,freeze:2}]),hit());
 assert.equal(hit([{...w,hp:0}]),hit());
 assert.equal(hit([{...w,progress:8}]),hit());
 assert.equal(hit([w],'ren'),hit([],'ren'));
 assert.equal(hit([w],'akira','boss'),hit([],'akira','boss'));
 assert.equal(hit([w],'akira','warden'),hit([],'akira','warden'));
});

test('Warden targeting survives checkpoint restore and selects the escort first',()=>{
 const s=TD.create(4);
 const [x,y]=s.path[0],cell=[y-1,y+1].filter(row=>row>=0&&row<TD.ROWS)
  .map(row=>row*TD.COLS+x).find(index=>!s.pathSet.has(index));
 assert.equal(TD.place(s,'blade',cell),'');
 assert.equal(TD.setTarget(s,cell,'warden'),true);
 const resumed=TD.restore(TD.checkpoint(s));
 assert.equal(TD.towerAt(resumed,cell).target,'warden');
 TD.startWave(resumed);
 const enemy=(type,progress)=>({type,progress,hp:500,maxHp:500,shield:0,phase:0});
 resumed.enemies=[enemy('scout',.5),enemy('warden',.1)];
 TD.step(resumed,.05);
 assert.equal(resumed.enemies[0].hp,500);
 assert.ok(resumed.enemies[1].hp<500);
});

test('Mirror Husks reinforce later waves without changing early campaign or existing Warden waves',()=>{
 assert.equal(TD.waveQueue(8,5).filter(t=>t!=='boss').length,TD.waveQueue(8,4).filter(t=>t!=='boss').length);
 assert.equal(TD.waveQueue(8,5).filter(t=>t==='husk').length,1);
 assert.equal(TD.waveQueue(11,0,'survival').filter(t=>t==='husk').length,1);
 assert.equal(TD.waveQueue(7,5).filter(t=>t==='warden').length,1);
 assert.equal(TD.waveQueue(8,0).includes('husk'),false);
 assert.equal(TD.waveQueue(8,5,'practice').includes('husk'),false);
});
test('A Mirror Husk splits once, preserves wave progress, and pays bounty and XP only once',()=>{
 const s=TD.create(5,{hero:'ren'});
 TD.startWave(s);s.hero.cooldown=100;
 s.spawnQueue=[];s.spawnTimer=100;
 const gold=s.gold,heroXP=s.hero.xp;
 const enemy={id:50,type:'husk',hp:1,maxHp:108,progress:2,shield:0};
 s.enemies=[enemy];
 const strike=()=>{
  const [x,y]=s.path[2];
  s.hero.skillCd=0;
  assert.equal(TD.heroSkill(s,y*TD.COLS+x),'');
  TD.step(s,.05);
 };
 assert.equal(TD.waveRemaining(s),1);
 strike();
 assert.equal(TD.waveRemaining(s),1);
 assert.equal(s.phase,'wave');
 assert.deepEqual(s.enemies.map(e=>[e.type,e.progress]),[['splinter',2],['splinter',1.68]]);
 assert.equal(new Set(s.enemies.map(e=>e.id)).size,2);
 assert.equal(s.hero.xp,heroXP+4);
 assert.equal(s.gold,gold+TD.ENEMIES.husk.bounty);
 strike();
 assert.equal(s.enemies.length,0);
 assert.equal(s.phase,'build');
 assert.equal(s.waveReport.bounty,TD.ENEMIES.husk.bounty);
 assert.equal(s.hero.xp,heroXP+4);
});
test('A lethal final burn tick seals the Husk even when burn expires during the tick',()=>{
 const s=TD.create(5);
 TD.startWave(s);
 const husk={type:'husk',id:50,hp:1,maxHp:108,progress:0,shield:0,burn:.01,burnDps:200};
 s.enemies=[husk];s.spawnQueue=[];
 TD.step(s,.05);
 assert.equal(husk.burn<=0,true);
 assert.equal(s.enemies.length,0);
 assert.equal(s.phase,'build');
 assert.equal(s.waveReport.kills,1);
});

test('Prism Scribe interrupts Warden protection temporarily and boosts direct shield damage',()=>{
 const s=TD.create(0);
 assert.equal(TD.place(s,'prism',11),'');
 assert.equal(TD.setTarget(s,11,'warden'),true);
 assert.equal(TD.startWave(s),true);
 const enemy=(type,progress,shield=0)=>({type,progress,shield,hp:1000,maxHp:1000});
 const ally=enemy('scout',1.2), warden=enemy('warden',.8);
 s.enemies=[ally,warden];s.spawnTimer=99;
 assert.equal(TD.wardSource(s,ally),warden);
 TD.step(s,.05);
 assert.ok(warden.hp<1000);
 assert.equal(warden.wardMuted,2.4);
 assert.equal(TD.wardSource(s,ally),null);
 s.towers[0].cooldown=99;
 for(let i=0;i<25;i++)TD.step(s,.1);
 assert.equal(warden.wardMuted,0);
 assert.equal(TD.wardSource(s,ally),warden);
 const shielded=enemy('shield',1,100);
 s.enemies=[shielded];s.towers[0].cooldown=0;
 const prism=TD.stats(s.towers[0],s);
 TD.step(s,.05);
 assert.ok(Math.abs(shielded.shield-(100-prism.damage*1.6))<1e-6);
 assert.equal(shielded.hp,1000);
});

test('A Prism Scribe save restores with an older guardian and rejects unknown tower IDs',()=>{
 const s=TD.create();
 assert.equal(TD.place(s,'blade',10),'');
 assert.equal(TD.place(s,'prism',11),'');
 let saved=TD.checkpoint(s);
 const restored=TD.restore(saved);
 assert.deepEqual(restored.towers.map(t=>[t.type,t.cell,t.level]),[['blade',10,1],['prism',11,1]]);
 assert.equal(restored.gold,s.gold);
 saved.towers[1].type='future-guardian';
 assert.equal(TD.restore(saved),null);
 saved.towers.pop();
 assert.equal(TD.restore(saved).towers[0].type,'blade');
});

test('Lotus Bell charges a fixed area, obeys pause, then slows only enemies left inside',()=>{
 const s=TD.create(0);
 assert.equal(TD.place(s,'bell',11),'');
 assert.equal(TD.startWave(s),true);
 s.spawnTimer=99;
 const enemy=(type,progress)=>({type,progress,shield:0,hp:1000,maxHp:1000});
 const leader=enemy('swift',1.2),ally=enemy('scout',1),outside=enemy('scout',8);
 s.enemies=[leader,ally];
 TD.step(s,.05);
 assert.equal(s.echoes.length,1);
 assert.deepEqual(s.echoes[0].to,TD.point(s,{progress:1.2}));
 assert.equal(leader.hp,1000);
 leader.progress=7;
 s.enemies.push(outside);
 const waiting=s.echoes[0].ttl;
 s.paused=true;TD.step(s,.1);
 assert.equal(s.echoes[0].ttl,waiting);
 s.paused=false;
 for(let i=0;i<5;i++)TD.step(s,.1);
 assert.equal(ally.hp,1000);
 TD.step(s,.05);
 assert.equal(ally.hp,1000-TD.stats(s.towers[0],s).damage);
 assert.ok(ally.slow>1.5);
 assert.equal(leader.hp,1000);assert.equal(outside.hp,1000);
 assert.equal(s.echoes.length,0);
});

test('Lotus Bell charges are discarded on wave clear and excluded from checkpoints',()=>{
 const s=TD.create(0);
 TD.place(s,'bell',11);TD.startWave(s);
 s.spawnQueue=[];
 s.enemies=[{type:'scout',progress:1,hp:40,maxHp:40}];
 TD.step(s,.05);
 assert.equal(s.echoes.length,1);
 s.enemies[0].hp=0;
 TD.step(s,.05);
 assert.equal(s.phase,'build');
 assert.deepEqual(s.echoes,[]);
 const cp=TD.checkpoint(s);
 assert.equal(Object.hasOwn(cp,'echoes'),false);
 const restored=TD.restore(cp);
 assert.equal(restored.towers[0].type,'bell');
 assert.deepEqual(restored.echoes,[]);
});

test('Mirror Empress replaces the Crystal Abyss mid-boss and preserves separate boss encounters',()=>{
 assert.equal(TD.waveQueue(8,9).at(-1),'empress');
 assert.equal(TD.waveQueue(8,8).at(-1),'sovereign');
 assert.equal(TD.waveQueue(16,9).at(-1),'boss');
 assert.equal(TD.waveQueue(16,0,'survival').at(-1),'empress');
 assert.equal(TD.waveQueue(15,0,'survival').at(-1),'boss');
 assert.equal(TD.isBoss('empress'),true);
 assert.equal(TD.isBoss('reflection'),false);
});

test('Mirror Empress summons just two linked reflections, preserves wave progress, and loses protection when both vanish',()=>{
 const s=TD.create(0,{hero:'akira'});
 TD.startWave(s);s.spawnQueue=[];s.spawnTimer=999;s.hero.cooldown=999;
 const boss={id:100,type:'empress',hp:600,maxHp:1000,shield:0,progress:2,phase:0};
 s.enemies=[boss];s.nextId=101;
 const starting=TD.waveRemaining(s);
 TD.step(s,.05);
 assert.equal(boss.mirrorAwakened,true);
 assert.equal(TD.waveRemaining(s),starting);
 const guards=TD.mirrorGuards(s,boss);
 assert.equal(guards.length,2);
 assert.ok(guards.every(g=>g.ownerId===boss.id&&g.progress>boss.progress));
 for(let i=0;i<5;i++)TD.step(s,.05);
 assert.deepEqual(TD.mirrorGuards(s,boss),guards);
 // Keep reflections out of this skill radius to measure direct damage to their owner.
 for(const g of guards){g.progress=10;g.hp=g.maxHp=500;}
 const strike=()=>{
  const p=TD.point(s,boss),before=boss.hp;
  s.hero.skillCd=0;
  assert.equal(TD.heroSkill(s,Math.floor(p.y)*TD.COLS+Math.floor(p.x)),'');
  return before-boss.hp;
 };
 const power=TD.heroCombatStats(s.hero,s).skillDamage;
 assert.ok(Math.abs(strike()-power*(1-TD.MIRROR_REDUCTION))<1e-6);
 guards[0].hp=0;
 assert.equal(TD.mirrorGuards(s,boss).length,1);
 assert.ok(Math.abs(strike()-power*(1-TD.MIRROR_REDUCTION))<1e-6);
 guards[1].hp=0;
 assert.ok(Math.abs(strike()-power)<1e-6);
 TD.step(s,.05);
 assert.equal(TD.mirrorGuards(s,boss).length,0);
 assert.equal(TD.waveRemaining(s),.5);
 assert.equal(s.hero.xp,0,'reflections award no extra XP');
});

test('Boss priority targets Mirror Empress instead of the leading scout',()=>{
 const s=TD.create(0);
 TD.place(s,'blade',11);TD.setTarget(s,11,'boss');TD.startWave(s);
 s.enemies=[{type:'scout',hp:1000,maxHp:1000,progress:1},{type:'empress',id:50,hp:1000,maxHp:1000,progress:.45}];
 TD.step(s,.05);
 assert.equal(s.enemies[0].hp,1000);
 assert.ok(s.enemies[1].hp<1000);
});

test('Crystal Abyss remains winnable from the first wave through both bosses',()=>{
 const s=playNew(9,'normal');
 assert.equal(s.phase,'won');
 assert.equal(s.wave,TD.MAPS[9].waves);
 assert.ok(s.lives>0);
});

test('The fixed Mirror Court challenge is playable on a clean install and can defeat the boss and reflections',()=>{
 const s=TD.createMirrorTrial();
 assert.equal(s.mode,'practice');
 assert.equal(s.scenario,'mirrors');
 assert.equal(s.fixedKit,true);
 assert.equal(s.hero.rank,1);
 assert.deepEqual(s.towers.map(t=>[t.type,t.cell,t.target]),[['prism',32,'warden'],['bell',31,'first']]);
 assert.equal(s.gold,1065);
 assert.equal(TD.wardensInMode(s.map,s.mode,s.scenario),true);
 assert.equal(TD.checkpoint(s),null);
 for(const type of ['flame','spirit','frost','nova','spirit','thunder']){
  const next=TD.placementSuggestions(s,type)[0];
  assert.equal(TD.place(s,type,next.cell),'');
 }
 const seen=new Set();
 for(let wave=1;wave<=3;wave++){
  if(wave>1)for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  assert.equal(TD.startWave(s),true);
  if(wave===3)assert.match(s.notice,/Mirror Empress incoming/);
  for(let i=0;i<50000&&s.phase==='wave';i++){
   TD.step(s,.05);
   for(const e of s.enemies)seen.add(e.type);
   if(s.hero.skillCd<=0&&s.enemies.length>=2){
    const e=s.enemies.find(e=>e.type==='husk')||s.enemies.find(e=>e.type==='empress')||s.enemies[0];
    const p=TD.point(s,e);TD.heroSkill(s,Math.floor(p.y)*TD.COLS+Math.floor(p.x));
   }
  }
  assert.equal(s.phase,wave===3?'won':'build');
 }
 for(const enemy of ['warden','husk','empress','reflection'])assert.ok(seen.has(enemy),enemy);
 assert.equal(s.lives,s.maxLives);
 assert.equal(TD.practiceObjective(s).complete,true);
 assert.equal(TD.checkpoint(s),null);
 assert.equal(s.practiceReports.length,3);
});

test('Ash Hound surges only when injured and unrestrained; later waves introduce one',()=>{
 const TD=require('../assets/web/tower-defense.js');
 function progress(hp,slow=0,freeze=0,paused=false){
  const s=TD.create(6);s.hero=null;TD.startWave(s);s.spawnQueue=[];s.paused=paused;
  const e={id:1,type:'hound',hp,maxHp:100,progress:2,slow,freeze};s.enemies=[e];
  const active=TD.houndSurging(e);TD.step(s,.05);return [e.progress-2,active];
 }
 const [healthy]=progress(51),[injured,surge]=progress(50);
 assert.ok(surge&&Math.abs(injured/healthy-1.5)<1e-8);
 assert.equal(progress(50,2)[1],false);assert.ok(progress(50,2)[0]<healthy);
 assert.equal(progress(50,0,2)[1],false);assert.ok(progress(50,0,2)[0]<healthy/10);
 assert.equal(progress(50,0,0,true)[0],0);
 assert.equal(TD.waveQueue(6,5).includes('hound'),false);
 assert.equal(TD.waveQueue(6,6).filter(x=>x==='hound').length,1);
 assert.equal(TD.waveQueue(13,0,'survival').includes('hound'),true);
 assert.equal(TD.waveQueue(1,9,'practice','mirrors').includes('hound'),false);
});

test('Gale Fan buys, pushes a foe once per guard, respects heavy immunity and restores formation',()=>{
 const s=TD.create(0);s.gold=500;
 assert.equal(TD.place(s,'gale',11),'');assert.equal(s.gold,380);
 assert.equal(TD.place(s,'gale',12),'');
 const cp=TD.restore(TD.checkpoint(s));assert.equal(cp.towers[0].type,'gale');
 assert.equal(TD.startWave(s),true);s.hero=null;s.spawnQueue=[];
 const e={id:80,type:'hound',hp:500,maxHp:500,progress:2,slow:0};s.enemies=[e];
 TD.step(s,.05);assert.ok(e.progress>1.25&&e.progress<1.4);assert.equal(e.pushGuard,3);
 const first=e.progress;s.towers.forEach(t=>t.cooldown=0);TD.step(s,.05);assert.ok(e.progress>first);
 e.pushGuard=.001;s.towers.forEach(t=>t.cooldown=0);const prev=e.progress;TD.step(s,.05);assert.ok(e.progress<prev);
 for(const type of ['boss','empress','titan']){
  const b={id:81,type,hp:500,maxHp:500,progress:2,slow:0};s.enemies=[b];s.towers.forEach(t=>t.cooldown=0);TD.step(s,.05);
  assert.ok(b.progress>=2);assert.ok(!b.pushGuard);
 }
});

test('Gale Run is achievable with a fixed kit and counts each pushed Hound only once',()=>{
 const s=TD.create(6,{mode:'practice',scenario:'galeRun',fixedKit:true});
 assert.equal(s.hero.type,'yuki');assert.equal(s.hero.rank,1);assert.equal(s.gold,1150);
 for(const [type,cell] of [['gale',21],['gale',11],['frost',34],['spirit',44],['spirit',46],['thunder',66]])assert.equal(TD.place(s,type,cell),'');
 for(let w=1;w<=3;w++){
  if(w>1)for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  assert.equal(TD.startWave(s),true);
  for(let i=0;i<50000&&s.phase==='wave';i++){
   TD.step(s,.05);
   if(s.hero.skillCd<=0&&s.enemies.length>=2){const e=s.enemies.find(e=>e.type==='hound')||s.enemies[0];const p=TD.point(s,e);TD.heroSkill(s,Math.floor(p.y)*10+Math.floor(p.x));}
  }
  assert.equal(s.phase,w===3?'won':'build');
 }
 assert.equal(s.lives,s.maxLives);assert.equal(TD.practiceObjective(s).complete,true);
 assert.ok(s.practiceStats.houndsPushed<=9);assert.equal(TD.checkpoint(s),null);
});

test('Tempest King charges at two thresholds, dashes, and is grounded by slows or freeze',()=>{
 const s=TD.create(10);s.hero=null;TD.startWave(s);s.spawnQueue=[];
 const e={id:88,type:'tempest',hp:650,maxHp:1000,progress:1,slow:0,freeze:0};s.enemies=[e];
 TD.step(s,.05);assert.equal(e.tempestStage,1);assert.equal(e.tempestCharge,1.2);
 const saved=e.tempestCharge;s.paused=true;TD.step(s,.1);assert.equal(e.tempestCharge,saved);s.paused=false;
 for(let i=0;i<13;i++)TD.step(s,.1);assert.ok(e.tempestDash>0);
 let start=e.progress;TD.step(s,.1);assert.ok(e.progress-start>.12);
 e.slow=2;TD.step(s,.1);assert.equal(e.tempestDash,0);assert.ok(e.tempestRecover>0);
 e.hp=300;for(let i=0;i<12;i++)TD.step(s,.1);assert.equal(e.tempestStage,2);
 e.freeze=2;TD.step(s,.1);assert.equal(e.tempestCharge,0);
 for(let i=0;i<30;i++)TD.step(s,.05);assert.equal(e.tempestStage,2);assert.equal(e.tempestDash,0);
 assert.ok(TD.isBoss('tempest'));assert.ok(TD.waveQueue(9,10).includes('tempest'));assert.ok(TD.waveQueue(18,0,'survival').includes('tempest'));
 assert.ok(TD.waveQueue(8,9).includes('empress'));assert.ok(TD.waveQueue(18,10).includes('boss'));
});

test('Storm Throne fixed challenge wins and grounds the Tempest King without campaign writes',()=>{
 const s=TD.createTempestTrial();assert.equal(s.gold,1325);assert.equal(s.hero.type,'yuki');
 for(const [t,c] of [['frost',27],['spirit',44],['spirit',37],['nova',53],['thunder',36],['flame',26],['frost',54]])assert.equal(TD.place(s,t,c),'');
 for(let w=1;w<=3;w++){
  if(w>1)for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  assert.ok(TD.startWave(s));
  for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);if(s.hero.skillCd<=0&&s.enemies.length>=2){const e=s.enemies.find(e=>e.type==='tempest')||s.enemies[0],p=TD.point(s,e);TD.heroSkill(s,Math.floor(p.y)*10+Math.floor(p.x));}}
  assert.equal(s.phase,w===3?'won':'build');
 }
 assert.equal(s.lives,15);assert.equal(s.practiceStats.tempestGrounded,2);assert.equal(TD.practiceObjective(s).complete,true);assert.equal(TD.checkpoint(s),null);
});

test('Jade Scarab shield recharges only after uninterrupted time without damage',()=>{
 const s=TD.create(8);TD.startWave(s);s.spawnQueue=[];
 const e={id:75,type:'scarab',hp:105,maxHp:105,shield:0,maxShield:70,progress:1,shellDelay:2.5};s.enemies=[e];
 for(let i=0;i<24;i++)TD.step(s,.1);
 assert.equal(e.shield,0);assert.equal(TD.shellRecharging(e),false);
 for(let i=0;i<12;i++)TD.step(s,.1);
 assert.ok(e.shield>15&&e.shield<25);assert.ok(TD.shellRecharging(e));
 e.burn=3.2;e.burnDps=1;const shield=e.shield;TD.step(s,.1);
 assert.equal(e.shield,shield);assert.equal(TD.shellRecharging(e),false);assert.ok(e.shellDelay>2);
 e.burn=0;s.paused=true;const delay=e.shellDelay;TD.step(s,.1);assert.equal(e.shellDelay,delay);s.paused=false;
 for(let i=0;i<75;i++)TD.step(s,.1);
 assert.equal(e.shield,70);assert.equal(TD.shellRecharging(e),false);
 assert.ok(TD.waveQueue(7,8).includes('scarab'));assert.ok(!TD.waveQueue(7,7).includes('scarab'));
 assert.ok(TD.waveQueue(15,0,'survival').includes('scarab'));
});

test('Sun Herald grants nonstacking 15% shorter intervals to nearby other guardians',()=>{
 const s=TD.create(0);s.gold=2000;
 for(const [type,cell] of [['blade',11],['blade',14],['sun',10],['sun',12]])assert.equal(TD.place(s,type,cell),'');
 const a=TD.towerAt(s,11),b=TD.towerAt(s,14),sun=TD.towerAt(s,10);
 assert.equal(TD.stats(a,s).interval,TD.TOWERS.blade.interval*.85);
 assert.equal(TD.stats(b,s).interval,TD.TOWERS.blade.interval);
 assert.equal(TD.stats(sun,s).interval,TD.TOWERS.sun.interval);
 const restored=TD.restore(TD.checkpoint(s));assert.equal(TD.stats(TD.towerAt(restored,11),restored).interval,TD.stats(a,s).interval);
 assert.ok(TD.startWave(restored));restored.spawnQueue=[];restored.enemies=[{id:90,type:'titan',hp:10000,maxHp:10000,progress:0}];
 TD.step(restored,.05);assert.equal(TD.towerAt(restored,11).cooldown,TD.TOWERS.blade.interval*.85);
 assert.equal(TD.sell(s,10),'');assert.equal(TD.stats(a,s).interval,TD.TOWERS.blade.interval*.85);
 assert.equal(TD.sell(s,12),'');assert.equal(TD.stats(a,s).interval,TD.TOWERS.blade.interval);
});

test('Jade Bastion fixed training can defeat all Scarabs and boost direct attacks',()=>{
 const s=TD.create(8,{mode:'practice',scenario:'jadeBastion',fixedKit:true});
 assert.equal(s.hero.type,'ren');assert.equal(s.gold,1500);
 for(const [type,cell] of [['sun',2],['prism',3],['blade',12],['flame',22],['spirit',23],['sun',43],['thunder',33],['nova',45],['frost',53],['spirit',46],['spirit',65],['thunder',56]])assert.equal(TD.place(s,type,cell),'');
 for(let w=1;w<=3;w++){
  if(w>1)for(const t of [...s.towers].reverse())if(t.type!=='sun'&&t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  assert.ok(TD.startWave(s));
  for(let i=0;i<50000&&s.phase==='wave';i++){
   TD.step(s,.05);
   if(s.hero.skillCd<=0&&(s.enemies.length>=2||s.enemies.some(e=>e.type==='boss'))){const e=s.enemies.find(e=>e.type==='boss')||s.enemies.find(e=>e.type==='scarab')||s.enemies[0],p=TD.point(s,e);TD.heroSkill(s,Math.floor(p.y)*10+Math.floor(p.x));}
  }
  assert.equal(s.phase,w===3?'won':'build');
 }
 assert.equal(s.lives,15);assert.equal(s.practiceStats.scarabs,9);assert.ok(s.practiceStats.sunScarabs>=3&&s.practiceStats.sunScarabs<=9);assert.ok(TD.practiceObjective(s).complete);assert.equal(TD.checkpoint(s),null);
});

test('Jade Sovereign channels two healing rituals and health damage interrupts them',()=>{
 const s=TD.create(8,{hero:'ren'});TD.startWave(s);s.spawnQueue=[];
 const e={id:98,type:'sovereign',hp:680,maxHp:1000,progress:2,slow:0,freeze:0,burn:0};s.enemies=[e];s.hero.cooldown=99;s.hero.cell=22;
 // Forest regeneration is disabled by burning on some maps; use a tiny initial
 // threshold margin so the starting forest tick cannot postpone the ritual.
 e.hp=679;TD.step(s,.05);assert.equal(e.jadeStage,1);assert.equal(e.jadeCharge,2.6);
 s.paused=true;TD.step(s,.1);assert.equal(e.jadeCharge,2.6);s.paused=false;
 const p=TD.point(s,e);assert.equal(TD.heroSkill(s,Math.floor(p.y)*10+Math.floor(p.x)),'');
 TD.step(s,.05);assert.equal(e.jadeCharge,0);assert.equal(e.jadeBroken,true);
 e.hp=300;for(let i=0;i<13;i++)TD.step(s,.1);assert.equal(e.jadeStage,2);assert.ok(e.jadeCharge>0);
 const before=e.hp;for(let i=0;i<27;i++)TD.step(s,.1);
 assert.equal(e.jadeCharge,0);assert.equal(e.jadeBroken,false);assert.ok(e.hp>=before+120);
 e.hp=200;for(let i=0;i<30;i++)TD.step(s,.05);assert.equal(e.jadeStage,2);assert.equal(e.jadeCharge,0);
 assert.ok(TD.isBoss('sovereign'));assert.ok(TD.waveQueue(8,8).includes('sovereign'));assert.ok(TD.waveQueue(17,0,'survival').includes('sovereign'));
});

test('Sovereign Court quick challenge wins and interrupts both healing rituals without campaign writes',()=>{
 const s=TD.createSovereignTrial();assert.equal(s.gold,1470);assert.equal(s.hero.type,'ren');
 for(const [type,cell] of [['sun',2],['prism',3],['blade',12],['flame',22],['spirit',23],['thunder',32],['nova',45],['frost',53],['spirit',46],['spirit',65],['thunder',56]])assert.equal(TD.place(s,type,cell),'');
 for(let w=1;w<=3;w++){
  if(w>1)for(const t of [...s.towers].reverse())if(t.type!=='sun'&&t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  assert.ok(TD.startWave(s));
  for(let i=0;i<50000&&s.phase==='wave';i++){
   TD.step(s,.05);
   if(s.hero.skillCd<=0&&(s.enemies.length>=2||s.enemies.some(e=>e.type==='sovereign'))){const e=s.enemies.find(e=>e.type==='sovereign'&&e.jadeCharge>0)||s.enemies.find(e=>e.type==='scarab')||s.enemies[0],p=TD.point(s,e);if(w!==3||e.type!=='sovereign'||e.jadeCharge>0)TD.heroSkill(s,Math.floor(p.y)*10+Math.floor(p.x));}
  }
  assert.equal(s.phase,w===3?'won':'build');
 }
 assert.equal(s.lives,15);assert.equal(s.practiceStats.jadeRituals,2);assert.equal(s.practiceStats.sovereigns,1);assert.ok(TD.practiceObjective(s).complete);assert.equal(TD.checkpoint(s),null);
});

test('Jade Labyrinth remains winnable through the Sovereign and Void Lord',()=>{
 const s=playNew(8,'normal');
 assert.equal(s.phase,'won');assert.equal(s.wave,TD.MAPS[8].waves);assert.ok(s.lives>0);
});

test('Sun placement suggestions prioritize newly boosted neighbors without buying',()=>{
 const s=TD.create(0);s.gold=2000;
 for(const [type,cell] of [['blade',10],['spirit',12],['frost',1],['sun',0]])assert.equal(TD.place(s,type,cell),'');
 const before=TD.checkpointJSON(s),p=TD.deploymentPlan(s,'sun',11);
 assert.deepEqual(p.aura.map(a=>[a.cell,a.already]),[[10,true],[12,false],[1,true]]);
 const hints=TD.placementSuggestions(s,'sun');
 assert.ok(hints[0].newSupport>=1);assert.ok(hints.every(h=>h.newSupport<=hints[0].newSupport));
 assert.equal(TD.checkpointJSON(s),before);
});

test('Dusk Binder disrupts nearby guardian attack intervals without stacking, fire and freeze disable it',()=>{
 const s=TD.create(9);s.gold=1000;TD.place(s,'blade',31);TD.place(s,'blade',11);
 TD.startWave(s);s.spawnQueue=[];
 const t=TD.towerAt(s,31),far=TD.towerAt(s,11);
 const e={id:40,type:'binder',hp:500,maxHp:500,progress:1,freeze:0,burn:0};
 // Crystal Abyss starts across row five; position above the lane.
 s.enemies=[e,{...e,id:41}];
 assert.ok(TD.binderSource(s,t));assert.equal(TD.stats(t,s).interval,TD.TOWERS.blade.interval*1.25);
 assert.equal(TD.stats(far,s).interval,TD.TOWERS.blade.interval);
 TD.step(s,.05);assert.equal(t.cooldown,TD.TOWERS.blade.interval*1.25);
 s.enemies[0].burn=2;s.enemies[1].freeze=2;
 assert.equal(TD.binderSource(s,t),null);assert.equal(TD.stats(t,s).interval,TD.TOWERS.blade.interval);
 assert.ok(TD.waveQueue(8,9).includes('binder'));assert.ok(TD.waveQueue(21,0,'survival').includes('binder'));
});

test('Moon Lance doubles its third hit on the same foe and resets when the target changes',()=>{
 const s=TD.create(0);s.gold=500;assert.equal(TD.place(s,'moon',11),'');const t=TD.towerAt(s,11);
 TD.startWave(s);s.spawnQueue=[];
 const a={id:50,type:'scout',hp:1000,maxHp:1000,progress:1},b={id:51,type:'scout',hp:1000,maxHp:1000,progress:1};
 s.enemies=[a];
 const shoot=()=>{t.cooldown=0;TD.step(s,.05);};
 shoot();assert.equal(a.hp,972);assert.equal(t.focusHits,1);
 shoot();assert.equal(a.hp,944);assert.equal(t.focusHits,2);
 shoot();assert.equal(a.hp,888);assert.equal(t.focusHits,0);
 shoot();assert.equal(t.focusHits,1);
 s.enemies=[b];shoot();assert.equal(b.hp,972);assert.equal(t.focusHits,1);assert.equal(t.focusId,51);
 s.enemies=[];TD.step(s,.05);assert.equal(s.phase,'build');assert.equal(t.focusHits,undefined);
 const restored=TD.restore(TD.checkpoint(s));assert.equal(TD.towerAt(restored,11).type,'moon');assert.equal(TD.towerAt(restored,11).focusHits,undefined);
});

test('Moonlit Siege fixed training combines Binder counters and distinct charged Moon Lance hits',()=>{
 const s=TD.create(9,{mode:'practice',scenario:'moonlitSiege',fixedKit:true});assert.equal(s.hero.type,'akira');assert.equal(s.gold,1650);
 for(const [type,cell] of [['moon',32],['flame',31],['sun',22],['moon',24],['frost',12],['moon',35],['sun',34],['flame',25],['spirit',45],['thunder',47],['frost',57],['nova',55]])assert.equal(TD.place(s,type,cell),'');
 for(let w=1;w<=3;w++){
  if(w>1)for(const t of [...s.towers].reverse())if(t.type!=='sun'&&t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);assert.ok(TD.startWave(s));
  for(let i=0;i<50000&&s.phase==='wave';i++){
   TD.step(s,.05);if(s.hero.skillCd<=0&&(s.enemies.length>=2||s.enemies.some(e=>e.type==='boss'))){const e=s.enemies.find(e=>e.type==='boss')||s.enemies.find(e=>e.type==='binder')||s.enemies[0],p=TD.point(s,e);TD.heroSkill(s,Math.floor(p.y)*10+Math.floor(p.x));}
  }
  assert.equal(s.phase,w===3?'won':'build');
 }
 assert.equal(s.lives,15);assert.equal(s.practiceStats.binders,6);assert.ok(s.practiceStats.moonStrikes>=3&&s.practiceStats.moonStrikes<=17);assert.ok(TD.practiceObjective(s).complete);assert.equal(TD.checkpoint(s),null);
});

test('Binder priority persists and targets disruptors before leading foes',()=>{
 const s=TD.create(9);s.gold=500;assert.equal(TD.place(s,'blade',31),'');assert.ok(TD.setTarget(s,31,'binder'));
 const a=TD.restore(TD.checkpoint(s));assert.equal(TD.towerAt(a,31).target,'binder');
 assert.ok(TD.bindersInMode(9,'campaign'));assert.ok(!TD.bindersInMode(8,'campaign'));assert.ok(TD.bindersInMode(9,'practice','moonlitSiege'));
 TD.startWave(a);a.spawnQueue=[];a.enemies=[{id:70,type:'scout',hp:500,maxHp:500,progress:1.8},{id:71,type:'binder',hp:500,maxHp:500,progress:1}];
 TD.step(a,.05);assert.equal(a.enemies[0].hp,500);assert.ok(a.enemies[1].hp<500);
});

test('Mist Courier death pulse speeds only nearby ordinary allies, nonstacking and prevented by slow or freeze',()=>{
 const setup=(status={})=>{
  const s=TD.create(10);TD.startWave(s);s.spawnQueue=[];
  const enemy=(type,id,progress,hp=500)=>({type,id,progress,hp,maxHp:500,slow:0,freeze:0,burn:0});
  const ally=enemy('scout',11,1.2),far=enemy('scout',12,5),boss=enemy('boss',13,1.3),courier={...enemy('courier',14,1,0),...status};
  s.enemies=[ally,far,boss,courier,{...courier,id:15}];return {s,ally,far,boss};
 };
 const {s,ally,far,boss}=setup();TD.step(s,.1);
 assert.ok(Math.abs(ally.progress-(1.2+TD.ENEMIES.scout.speed*.125))<1e-9);
 assert.ok(Math.abs(far.progress-(5+TD.ENEMIES.scout.speed*.1))<1e-9);
 assert.equal(boss.courierHaste,undefined);assert.ok(ally.courierHaste>2&&ally.courierHaste<2.4);
 for(let i=0;i<25;i++)TD.step(s,.1);
 assert.equal(ally.courierHaste,0);
 for(const status of [{slow:2},{freeze:2}]){
  const f=setup(status);TD.step(f.s,.1);assert.equal(f.ally.courierHaste,undefined);assert.ok(Math.abs(f.ally.progress-(1.2+TD.ENEMIES.scout.speed*.1))<1e-9);
 }
 assert.ok(TD.waveQueue(7,10).includes('courier'));assert.ok(TD.waveQueue(22,0,'survival').includes('courier'));
});

test('Tide Keeper cleanses courier haste across a cluster and suppresses lethal courier pulse',()=>{
 const s=TD.create(0);s.gold=1000;assert.equal(TD.place(s,'tide',11),'');TD.startWave(s);s.spawnQueue=[];
 const e=(type,id,progress,hp=500)=>({type,id,progress,hp,maxHp:500,slow:0,freeze:0,burn:0,courierHaste:2});
 const courier=e('courier',91,1.4,10),ally=e('scout',92,1.1),far=e('scout',93,5);
 s.enemies=[courier,ally,far];TD.step(s,.05);
 assert.ok(!s.enemies.includes(courier));assert.equal(ally.hp,486);assert.equal(ally.courierHaste,0);assert.ok(ally.slow>1);
 assert.equal(far.hp,500);assert.ok(far.courierHaste>0);
 assert.ok(s.effects.some(f=>f.kind==='tide'&&f.radius===1.05));
});

test('Mist Harbor fixed training rewards prevention of courier pulses, not merely pulse-free isolation',()=>{
 const s=TD.create(6,{mode:'practice',scenario:'mistHarbor',fixedKit:true});
 assert.equal(s.hero.type,'yuki');assert.equal(s.gold,1650);
 for(const [type,cell] of [['tide',20],['frost',21],['tide',11],['sun',4],['spirit',23],['tide',24],['frost',34],['spirit',44],['blade',46],['spirit',47],['thunder',67],['nova',68]])assert.equal(TD.place(s,type,cell),'');
 for(let w=1;w<=3;w++){
  if(w>1)for(const t of [...s.towers].reverse())if(t.type!=='sun'&&t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  assert.ok(TD.startWave(s));for(let i=0;i<50000&&s.phase==='wave';i++){
   TD.step(s,.05);
   if(s.hero.skillCd<=0&&(s.enemies.length>=2||s.enemies.some(e=>e.type==='boss'))){const e=s.enemies.find(e=>e.type==='courier')||s.enemies[0],p=TD.point(s,e);TD.heroSkill(s,Math.floor(p.y)*10+Math.floor(p.x));}
  }
  assert.equal(s.phase,w===3?'won':'build');
 }
 assert.equal(s.lives,15);assert.equal(s.practiceStats.couriers,6);assert.ok(s.practiceStats.quietCouriers>=4&&s.practiceStats.quietCouriers<=6);assert.ok(TD.practiceObjective(s).complete);assert.equal(TD.checkpoint(s),null);
});

test('Mist Regent shields nearby ordinary escorts only, slow or freeze interrupts both telegraphed veils',()=>{
 const s=TD.create(11);TD.startWave(s);s.spawnQueue=[];
 const e=(type,id,progress,hp=500)=>({type,id,progress,hp,maxHp:500,slow:0,freeze:0,burn:0,shield:0,maxShield:0});
 const boss={...e('regent',80,1,324),maxHp:500},ally=e('scout',81,1.1),far=e('scout',82,6),other=e('boss',83,1.2);
 s.enemies=[boss,ally,far,other];
 TD.step(s,.05);assert.equal(boss.mistCharge,2);boss.slow=1;TD.step(s,.05);assert.equal(boss.mistCharge,0);assert.equal(boss.mistBlocked,true);assert.equal(ally.shield,0);
 boss.hp=145;for(let i=0;i<13;i++)TD.step(s,.1);assert.equal(boss.mistStage,2);assert.ok(boss.mistCharge>0);
 // Preserve escort proximity and ensure the effect does not stack on existing shields.
 ally.shield=120;ally.maxShield=120;
 const nearby=e('scout',84,boss.progress+.1);s.enemies.push(nearby);
 for(let i=0;i<22;i++){ally.progress=boss.progress+.1;nearby.progress=boss.progress+.2;other.progress=boss.progress+.1;TD.step(s,.1);}
 assert.equal(boss.mistCharge,0);assert.equal(boss.mistBlocked,false);assert.equal(ally.shield,120);assert.equal(nearby.shield,100);assert.equal(other.shield,0);assert.equal(far.shield,0);
 assert.ok(TD.isBoss('regent'));assert.ok(TD.waveQueue(10,11).includes('regent'));assert.ok(TD.waveQueue(19,0,'survival').includes('regent'));
});

test('Mist Court quick challenge restores no campaign and can break both veils',()=>{
 const s=TD.createMistTrial();assert.equal(s.gold,1570);assert.equal(s.hero.type,'yuki');
 for(const [type,cell] of [['tide',42],['frost',32],['sun',22],['spirit',23],['tide',33],['frost',45],['spirit',46],['thunder',56],['frost',63],['nova',68],['spirit',58]])assert.equal(TD.place(s,type,cell),'');
 for(let w=1;w<=3;w++){
  if(w>1)for(const t of [...s.towers].reverse())if(t.type!=='sun'&&t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  assert.ok(TD.startWave(s));
  for(let i=0;i<50000&&s.phase==='wave';i++){
   TD.step(s,.05);
   if(s.hero.skillCd<=0&&(s.enemies.length>=2||s.enemies.some(e=>e.type==='regent'))){const e=s.enemies.find(e=>e.type==='regent')||s.enemies[0],p=TD.point(s,e);if(e.type!=='regent'||e.mistCharge>0)TD.heroSkill(s,Math.floor(p.y)*10+Math.floor(p.x));}
  }
  assert.equal(s.phase,w===3?'won':'build');
 }
 assert.equal(s.lives,15);assert.equal(s.practiceStats.regents,1);assert.equal(s.practiceStats.veilsBroken,2);assert.ok(TD.practiceObjective(s).complete);assert.equal(TD.checkpoint(s),null);
});

test('Neon Harbor Resonance Docks expand actual area strikes only and remain save compatible',()=>{
 const s=TD.create(6);s.gold=1000;assert.equal(TD.place(s,'tide',21),'');
 const t=TD.towerAt(s,21);
 assert.equal(TD.buildTerrainAt(s,21).name,'Resonance Dock');
 assert.equal(TD.buildTerrainAt(s,20),null);
 assert.equal(TD.stats(t,s).splash,1.35);assert.equal(TD.stats({...t,cell:20},s).splash,1.05);
 assert.equal(TD.stats({...t,type:'nova'},s).splash,1.2);
 assert.equal(TD.stats({...t,type:'blade'},s).splash,0.9);
 assert.equal(TD.stats({...t,type:'bell',spec:'spread'},s).splash,1.8);
 assert.equal(TD.deploymentPlan(s,'tide',24).splash,1.35);
 assert.equal(TD.stats(TD.towerAt(TD.restore(TD.checkpoint(s)),21),s).splash,1.35);
 TD.startWave(s);s.spawnQueue=[];
 // Along the right-angle path near the first dock, target at progress 1.8,
 // neighbor 1.2 path tiles behind (outside the normal 1.05 area).
 const e=(id,progress)=>({id,type:'scout',progress,hp:500,maxHp:500,slow:0,freeze:0,burn:0});
 const a=e(70,1.8),b=e(71,.6);s.enemies=[a,b];TD.step(s,.05);
 assert.equal(a.hp,486);assert.equal(b.hp,486);assert.ok(b.slow>0);
});

test('Ashen Temple Ember Rifts amplify burn damage on actual route segments, no permanent buff',()=>{
 const s=TD.create(7);TD.startWave(s);s.spawnQueue=[];
 const i=s.path.findIndex(([x,y])=>y*10+x===42);assert.ok(i>=0);
 assert.equal(TD.pathTerrainAt(s,42).burnMultiplier,1.5);
 assert.equal(TD.pathTerrainAt(s,32),null);
 const e=(id,progress)=>({id,type:'scout',progress,hp:500,maxHp:500,burn:3,burnDps:20});
 const a=e(20,i+.1),b=e(21,i+1.1);s.enemies=[a,b];
 TD.step(s,.1);assert.equal(a.hp,497);assert.equal(b.hp,498);
 a.progress=i+1.1;TD.step(s,.1);assert.equal(a.hp,495);assert.equal(b.hp,496);
 assert.equal(a.burnDps,20);assert.equal(b.burnDps,20);
});

test('Cinder Carapace resists periodic burn only while its shield is intact, Prism exposes the core',()=>{
 const s=TD.create(7);s.gold=1000;assert.equal(TD.place(s,'prism',51),'');TD.startWave(s);s.spawnQueue=[];
 const i=s.path.findIndex(([x,y])=>y*10+x===42);
 const e={id:51,type:'cinder',hp:500,maxHp:500,shield:26,maxShield:65,progress:i+.1,burn:3,burnDps:20};
 const tower=TD.towerAt(s,51);tower.cooldown=99;s.enemies=[e];TD.step(s,.1);
 assert.equal(e.hp,500);assert.equal(e.shield,26);assert.ok(e.burn<3);
 tower.cooldown=0;TD.step(s,.1);
 assert.equal(e.shield,0);assert.ok(e.hp<497);assert.ok(e.hp>496);
 const before=e.hp;TD.step(s,.1);assert.equal(e.hp,before-3);
 assert.ok(TD.waveQueue(8,7).includes('cinder'));assert.ok(TD.waveQueue(23,0,'survival').includes('cinder'));
});

test('Phoenix Brazier ignites nearby foes without stacking and benefits from Resonance Dock area',()=>{
 const s=TD.create(0);s.gold=1000;assert.equal(TD.place(s,'phoenix',11),'');TD.startWave(s);s.spawnQueue=[];
 const e=(id,progress)=>({id,type:'scout',progress,hp:500,maxHp:500,burn:0,burnDps:0});
 const a=e(10,1.5),b=e(11,.7),far=e(12,3.5);
 const tower=TD.towerAt(s,11);s.enemies=[a,b,far];TD.step(s,.05);
 // Both are directly damaged, then periodically burned; distant enemy is untouched.
 assert.ok(a.hp<482&&b.hp<482);assert.equal(far.hp,500);assert.equal(a.burnDps,7.2);assert.equal(b.burnDps,7.2);
 tower.cooldown=0;TD.step(s,.05);assert.equal(a.burnDps,7.2);assert.equal(b.burnDps,7.2);assert.ok(a.burn<=3);
 const dock=TD.create(6);assert.equal(TD.stats({type:'phoenix',cell:21,level:1},dock).splash,1.3);
 const build=TD.create(0);build.gold=200;TD.place(build,'phoenix',11);assert.equal(TD.restore(TD.checkpoint(build)).towers[0].type,'phoenix');
});

test('Cinder Forge fixed tactical training exposes and burns at least four different cores',()=>{
 const s=TD.create(7,{mode:'practice',scenario:'cinderForge',fixedKit:true});assert.equal(s.gold,1750);assert.equal(s.hero.type,'akira');
 for(const [type,cell] of [['prism',51],['phoenix',41],['sun',31],['prism',43],['flame',33],['phoenix',25],['prism',35],['frost',45],['spirit',46],['thunder',65],['flame',66],['spirit',68]])assert.equal(TD.place(s,type,cell),'');
 for(let w=1;w<=3;w++){
  if(w>1)for(const t of [...s.towers].reverse())if(t.type!=='sun'&&t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  assert.ok(TD.startWave(s));
  for(let i=0;i<50000&&s.phase==='wave';i++){
   TD.step(s,.05);
   if(s.hero.skillCd<=0&&(s.enemies.length>=2||s.enemies.some(e=>e.type==='boss'))){const e=s.enemies.find(e=>e.type==='cinder'&&!(e.shield>0))||s.enemies.find(e=>e.type==='boss')||s.enemies[0],p=TD.point(s,e);TD.heroSkill(s,Math.floor(p.y)*10+Math.floor(p.x));}
  }
  assert.equal(s.phase,w===3?'won':'build');
 }
 assert.equal(s.lives,15);assert.equal(s.practiceStats.cinders,6);assert.ok(s.practiceStats.cinderBurns>=4&&s.practiceStats.cinderBurns<=6);assert.ok(TD.practiceObjective(s).complete);assert.equal(TD.checkpoint(s),null);
});

test('Campaign boss forecast derives exact encounters from actual wave queues',()=>{
 for(let map=0;map<TD.MAPS.length;map++){
  const expected=Array.from({length:TD.MAPS[map].waves},(_,i)=>TD.waveQueue(i+1,map).filter(TD.isBoss).map(type=>({wave:i+1,type}))).flat();
  assert.deepEqual(TD.campaignBosses(map),expected);
 }
 assert.deepEqual(TD.campaignBosses(0),[{wave:10,type:'boss'}]);
 assert.deepEqual(TD.campaignBosses(11),[{wave:10,type:'regent'},{wave:20,type:'boss'}]);
 assert.deepEqual(TD.campaignBosses(-1),[]);
});

test('Aurora Observatory is a playable 22-wave expansion with three scheduled bosses and valid formations',()=>{
 const s=playNew(12,'normal');assert.equal(s.phase,'won');assert.equal(s.wave,22);assert.ok(s.lives>0);
 assert.deepEqual(TD.campaignBosses(12),[{wave:11,type:'tempest'},{wave:16,type:'regent'},{wave:22,type:'matriarch'}]);
 const fresh=TD.create(12);for(const cell of TD.MAPS[12].buildTerrain.cells)assert.ok(!fresh.pathSet.has(cell));
 assert.equal(TD.restore(TD.checkpoint(fresh)).map,12);
});

test('Aurora Wells accelerate hero skill cooldown only while occupied, not movement or normal attacks',()=>{
 const s=TD.create(12,{hero:'ren'});TD.startWave(s);s.spawnQueue=['scout'];s.spawnTimer=99;
 const h=s.hero;h.cell=11;h.skillCd=10;h.moveCd=3;h.cooldown=5;
 assert.equal(TD.pathTerrainAt(s,11).heroRecovery,1.25);
 TD.step(s,.1);assert.equal(h.skillCd,9.875);assert.equal(h.moveCd,2.9);assert.equal(h.cooldown,4.9);
 h.cell=12;TD.step(s,.1);assert.ok(Math.abs(h.skillCd-9.775)<1e-9);assert.equal(TD.pathTerrainAt(s,12),null);
 for(const cell of TD.MAPS[12].pathTerrain.cells)assert.ok(s.pathSet.has(cell));
});

test('Astral Moth veil responds to actual hero position and burns bypass the reduction',()=>{
 const s=TD.create(12,{hero:'ren'});s.gold=500;assert.equal(TD.place(s,'blade',30),'');TD.startWave(s);s.spawnQueue=[];
 const tower=TD.towerAt(s,30),e={id:44,type:'moth',progress:1,hp:500,maxHp:500};
 s.enemies=[e];s.hero.cell=79;s.hero.cooldown=99;
 assert.ok(TD.mothVeiled(s,e));TD.step(s,.05);assert.ok(Math.abs(e.hp-485.3)<1e-9);
 s.hero.cell=41;tower.cooldown=0;TD.step(s,.05);assert.ok(!TD.mothVeiled(s,e));assert.ok(Math.abs(e.hp-464.3)<1e-9);
 s.hero.cell=79;tower.cooldown=99;e.burn=1;e.burnDps=20;const before=e.hp;TD.step(s,.1);assert.equal(e.hp,before-2);
 assert.ok(TD.waveQueue(8,12).includes('moth'));assert.ok(TD.waveQueue(26,0,'survival').includes('moth'));
});

test('Astral Matriarch constellation is interrupted by a nearby hero and otherwise summons exactly two moths',()=>{
 const s=TD.create(12,{hero:'ren'});TD.startWave(s);s.spawnQueue=[];
 const boss={id:99,type:'matriarch',hp:320,maxHp:500,progress:2,shield:0,maxShield:0};
 s.enemies=[boss];s.hero.cell=79;s.hero.cooldown=99;
 TD.step(s,.05);assert.equal(boss.astralCharge,2.6);assert.equal(boss.astralStage,1);
 s.hero.cell=31;TD.step(s,.05);assert.equal(boss.astralCharge,0);assert.equal(boss.astralBlocked,true);assert.equal(s.enemies.length,1);
 s.hero.cell=79;boss.hp=149;for(let i=0;i<13;i++)TD.step(s,.1);assert.equal(boss.astralStage,2);
 for(let i=0;i<30;i++)TD.step(s,.1);
 assert.equal(boss.astralBlocked,false);assert.equal(s.enemies.filter(e=>e.type==='moth').length,2);
 for(let i=0;i<20;i++)TD.step(s,.1);
 assert.equal(s.enemies.filter(e=>e.type==='moth').length,2);
 assert.ok(TD.isBoss('matriarch'));assert.ok(TD.waveQueue(22,12).includes('matriarch'));assert.ok(TD.waveQueue(31,0,'survival').includes('matriarch'));
});

test('Astral Court quick trial wins with a hero-proximity constellation interrupt',()=>{
 const s=TD.createAstralTrial();assert.equal(s.gold,1600);assert.equal(s.hero.type,'yuki');
 for(const [type,cell] of [['frost',10],['sun',22],['spirit',3],['tide',15],['prism',35],['spirit',45],['moon',54],['frost',55],['thunder',74],['spirit',75],['phoenix',77]])assert.equal(TD.place(s,type,cell),'');
 for(let w=1;w<=3;w++){
  if(w>1)for(const t of [...s.towers].reverse())if(t.type!=='sun'&&t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  assert.ok(TD.startWave(s));for(let i=0;i<50000&&s.phase==='wave';i++){
   TD.step(s,.05);
   const e=s.enemies.find(e=>e.type==='matriarch')||s.enemies.find(e=>e.type==='moth')||s.enemies[0];
   if(e){const q=TD.point(s,e),cell=Math.floor(q.y)*10+Math.floor(q.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&(s.enemies.length>=2||e.type==='matriarch'))TD.heroSkill(s,cell);}
  }
  assert.equal(s.phase,w===3?'won':'build');
 }
 assert.equal(s.lives,15);assert.equal(s.practiceStats.matriarchs,1);assert.equal(s.practiceStats.constellationsBroken,2);assert.ok(TD.practiceObjective(s).complete);assert.equal(TD.checkpoint(s),null);
});

test('Rune Leech reduces hero skill recovery by 40% in range, nonstacking and disabled by freeze',()=>{
 const s=TD.create(12,{hero:'ren'});TD.startWave(s);s.spawnQueue=['scout'];s.spawnTimer=99;
 const h=s.hero;h.cell=11;h.skillCd=10;h.moveCd=3;h.cooldown=99;
 const index=s.path.findIndex(([x,y])=>y*10+x===11);
 const e={id:901,type:'leech',progress:index,hp:500,maxHp:500},f={...e,id:902};
 s.enemies=[e,f];assert.equal(TD.heroRecovery(s),.75);TD.step(s,.1);
 assert.ok(Math.abs(h.skillCd-9.925)<1e-9);assert.equal(h.moveCd,2.9);
 e.freeze=3;f.freeze=3;assert.equal(TD.heroLeechSource(s),null);assert.equal(TD.heroRecovery(s),1.25);TD.step(s,.1);
 assert.ok(Math.abs(h.skillCd-9.8)<1e-9);
 h.cell=79;e.freeze=0;f.freeze=0;assert.equal(TD.heroRecovery(s),1);
 assert.ok(TD.waveQueue(9,12).includes('leech'));assert.ok(TD.waveQueue(27,0,'survival').includes('leech'));
});

test('Star Weaver boosts hero skill recovery in its aura, no stacking and no movement cooldown bonus',()=>{
 const s=TD.create(12,{hero:'ren'});s.gold=1000;assert.equal(TD.place(s,'weaver',10),'');assert.equal(TD.place(s,'weaver',0),'');
 s.hero.cell=11;assert.equal(TD.heroRecovery(s),1.5);assert.ok(TD.heroWeaverSource(s));
 const restored=TD.restore(TD.checkpoint(s));assert.equal(restored.towers[0].type,'weaver');assert.equal(TD.heroRecovery(restored),1.5);
 TD.startWave(s);s.spawnQueue=['scout'];s.spawnTimer=99;s.hero.skillCd=10;s.hero.moveCd=3;s.hero.cooldown=99;TD.step(s,.1);assert.equal(s.hero.skillCd,9.85);assert.equal(s.hero.moveCd,2.9);
 s.hero.cell=79;assert.equal(TD.heroRecovery(s),1);assert.equal(TD.heroWeaverSource(s),null);
});

test('Rune Watch fixed drill measures actual supported recovery and kills, not idle time',()=>{
 const s=TD.create(12,{mode:'practice',scenario:'runeWatch',fixedKit:true});
 assert.equal(s.hero.type,'yuki');assert.equal(s.gold,1850);TD.moveHero(s,23);
 for(const [type,cell] of [['weaver',22],['tide',23],['frost',10],['spirit',3],['prism',35],['tide',15],['sun',25],['spirit',45],['moon',54],['frost',55],['thunder',74],['phoenix',77]])assert.equal(TD.place(s,type,cell),'');
 for(let w=1;w<=3;w++){
  if(w>1)for(const t of [...s.towers].reverse())if(!['sun','weaver'].includes(t.type)&&t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  assert.ok(TD.startWave(s));for(let i=0;i<50000&&s.phase==='wave';i++){
   TD.step(s,.05);const e=s.enemies.find(e=>e.type==='leech')||s.enemies[0];
   if(e&&s.hero.skillCd<=0&&(s.enemies.length>=2||e.type==='boss')){const q=TD.point(s,e);TD.heroSkill(s,Math.floor(q.y)*10+Math.floor(q.x));}
  }
  assert.equal(s.phase,w===3?'won':'build');
 }
 assert.equal(s.lives,15);assert.equal(s.practiceStats.leeches,6);assert.ok(s.practiceStats.weaverTime>=5);assert.ok(TD.practiceObjective(s).complete);assert.equal(TD.checkpoint(s),null);
});

test('Star Weaver placement prioritizes new hero support and does not mutate the battle',()=>{
 const s=TD.create(0,{hero:'akira'});s.gold=500;TD.moveHero(s,11);
 const before=TD.checkpointJSON(s),a=TD.deploymentPlan(s,'weaver',12),far=TD.deploymentPlan(s,'weaver',79);
 assert.deepEqual(a.heroAura,{cell:11,inRange:true,already:false});assert.equal(far.heroAura.inRange,false);
 assert.ok(TD.placementSuggestions(s,'weaver').every(p=>p.newHero===1));assert.equal(TD.checkpointJSON(s),before);
 TD.place(s,'weaver',12);assert.equal(TD.deploymentPlan(s,'weaver',10).heroAura.already,true);
 assert.ok(TD.placementSuggestions(s,'weaver').every(p=>p.newHero===0));
});

test('Hero recovery preview combines well and support at a potential destination without moving or saving',()=>{
 const s=TD.create(12,{hero:'ren'});s.gold=1000;TD.place(s,'weaver',10);TD.moveHero(s,79);
 const before=TD.checkpointJSON(s);
 assert.equal(TD.heroRecoveryAt(s,11),1.5);
 assert.equal(TD.heroRecoveryAt(s,79),1);
 assert.equal(TD.heroRecovery(s),1);assert.equal(s.hero.cell,79);assert.equal(TD.checkpointJSON(s),before);
});

test('Sora Gale Break pushes ordinary foes once, slows survivors and cannot push bosses or Titans',()=>{
 const s=TD.create(0,{hero:'sora'});TD.startWave(s);s.spawnQueue=[];
 const e=(id,type,progress)=>({id,type,progress,hp:500,maxHp:500,shield:0});
 const a=e(1,'scout',2),b=e(2,'boss',1.8),c=e(3,'titan',2.1),d={...e(4,'swift',2.2),pushGuard:2};s.enemies=[a,b,c,d];
 assert.equal(TD.heroSkill(s,22),'');assert.equal(s.hero.skillCd,23);
 assert.equal(a.progress,1.15);assert.equal(a.pushGuard,3);assert.equal(a.slow,1.4);
 assert.equal(b.progress,1.8);assert.equal(c.progress,2.1);assert.equal(d.progress,2.2);assert.equal(d.slow,1.4);
 const fresh=TD.create(0,{hero:'sora',rank:4});const restored=TD.restore(TD.checkpoint(fresh));assert.equal(restored.hero.type,'sora');assert.equal(restored.hero.rank,4);
});

test('Wind Gate fixed drill measures only distinct Hounds pushed by Sora, not Gale Fan',()=>{
 const s=TD.create(6,{mode:'practice',scenario:'windGate',fixedKit:true});
 assert.equal(s.hero.type,'sora');assert.equal(s.gold,1700);
 for(const [type,cell] of [['frost',43],['spirit',64],['sun',11],['nova',4],['blade',23],['flame',24],['frost',34],['spirit',44],['blade',46],['spirit',47],['thunder',67],['nova',68]])assert.equal(TD.place(s,type,cell),'');
 for(let w=1;w<=3;w++){
  if(w>1)for(const t of [...s.towers].reverse())if(t.type!=='sun'&&t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  assert.ok(TD.startWave(s));for(let i=0;i<50000&&s.phase==='wave';i++){
   TD.step(s,.05);
   const hounds=s.enemies.filter(e=>e.type==='hound'&&!e.soraCounted&&e.progress>.1);const e=hounds.length>=2?hounds[0]:s.enemies.find(e=>e.type==='boss');
   if(e&&s.hero.skillCd<=0){const q=TD.point(s,e);TD.heroSkill(s,Math.floor(q.y)*10+Math.floor(q.x));}
  }
  assert.equal(s.phase,w===3?'won':'build');
 }
 assert.equal(s.lives,15);assert.equal(s.practiceStats.windHounds,6);assert.ok(s.practiceStats.soraHounds>=3&&s.practiceStats.soraHounds<=6,JSON.stringify(s.practiceStats));assert.ok(TD.practiceObjective(s).complete);assert.equal(TD.checkpoint(s),null);
});

test('Anchor Sentinel resists Gale Fan and Gale Break only until its shield is broken',()=>{
 const s=TD.create(0,{hero:'sora'});s.gold=1000;TD.place(s,'gale',11);TD.startWave(s);s.spawnQueue=[];
 const e={id:16,type:'anchor',progress:1.4,hp:500,maxHp:500,shield:300,maxShield:300};s.enemies=[e];s.hero.cooldown=99;
 const tower=TD.towerAt(s,11);TD.step(s,.05);assert.equal(e.pushGuard,undefined);assert.ok(e.progress>1.4);assert.ok(TD.anchored(e));
 const before=e.progress;TD.heroSkill(s,21);assert.equal(e.progress,before);assert.ok(TD.anchored(e));
 e.shield=0;tower.cooldown=0;TD.step(s,.05);assert.ok(e.pushGuard>0);assert.ok(e.progress<before);
 e.pushGuard=0;s.hero.skillCd=0;const p=e.progress;TD.heroSkill(s,21);assert.ok(e.progress<p);
 assert.ok(TD.waveQueue(13,12).includes('anchor'));assert.ok(TD.waveQueue(29,0,'survival').includes('anchor'));
});

test('Rift Hammer only pushes on an actual shield break and respects immunity',()=>{
 const s=TD.create(0);s.gold=1000;TD.place(s,'rift',11);TD.startWave(s);s.spawnQueue=[];const t=TD.towerAt(s,11);
 const e={id:17,type:'anchor',progress:1.4,hp:500,maxHp:500,shield:150,maxShield:150};s.enemies=[e];
 TD.step(s,.05);assert.equal(e.shield,69);assert.equal(e.pushGuard,undefined);const before=e.progress;
 t.cooldown=0;TD.step(s,.05);assert.equal(e.shield,0);assert.ok(e.progress<before-1);assert.ok(e.pushGuard>0);
 e.progress=1.4;e.pushGuard=0;t.cooldown=0;TD.step(s,.05);assert.ok(e.progress>1.4);assert.equal(e.pushGuard,0);
 e.type='titan';e.shield=10;e.progress=1.4;t.cooldown=0;TD.step(s,.05);assert.equal(e.shield,0);assert.ok(e.progress>1.4);
});

test('Anchor Break fixed drill rewards actual distinct Rift Hammer shield-break knockbacks',()=>{
 const s=TD.create(0,{mode:'practice',scenario:'anchorBreak',fixedKit:true});
 assert.equal(s.hero.type,'sora');assert.equal(s.gold,1800);
 for(const [type,cell] of [['rift',12],['rift',13],['rift',14],['frost',34],['spirit',44],['sun',45],['nova',47],['thunder',37],['spirit',57],['frost',65],['nova',25],['spirit',35]])assert.equal(TD.place(s,type,cell),'');
 for(let w=1;w<=3;w++){
  if(w>1)for(const t of [...s.towers].reverse())if(!['sun','rift'].includes(t.type)&&t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  assert.ok(TD.startWave(s));for(let i=0;i<50000&&s.phase==='wave';i++){
   TD.step(s,.05);const e=s.enemies.find(e=>e.type==='boss');if(e&&s.hero.skillCd<=0){const q=TD.point(s,e);TD.heroSkill(s,Math.floor(q.y)*10+Math.floor(q.x));}
  }assert.equal(s.phase,w===3?'won':'build');
 }
 assert.equal(s.lives,15);assert.equal(s.practiceStats.anchors,6);assert.ok(s.practiceStats.riftAnchors>=3&&s.practiceStats.riftAnchors<=6);assert.ok(TD.practiceObjective(s).complete);assert.equal(TD.checkpoint(s),null);
});

test('Shield priority selects a currently shielded foe then returns to First when none remain',()=>{
 const s=TD.create(0);s.gold=1000;TD.place(s,'rift',11);const t=TD.towerAt(s,11);t.target='shielded';
 const cp=TD.restore(TD.checkpoint(s));assert.equal(TD.towerAt(cp,11).target,'shielded');
 TD.startWave(s);s.spawnQueue=[];const a={id:1,type:'scout',progress:1.65,hp:500,maxHp:500,shield:0};
 const b={id:2,type:'anchor',progress:1.1,hp:500,maxHp:500,shield:150,maxShield:150};s.enemies=[a,b];
 TD.step(s,.05);assert.equal(a.hp,500);assert.equal(b.shield,69);
 b.shield=0;t.cooldown=0;TD.step(s,.05);assert.equal(a.hp,464);assert.equal(b.hp,500);
});

test('Clockwork Bastion has a unique route, three valid special tiles and genuine boss waves',()=>{
 const s=TD.create(13);assert.equal(s.totalWaves,24);assert.equal(s.gold,720);
 assert.ok(TD.MAPS[13].buildTerrain.cells.every(i=>!s.pathSet.has(i)));
 assert.deepEqual(TD.campaignBosses(13).map(x=>[x.wave,x.type]),[[12,'sovereign'],[18,'matriarch'],[24,'chronarch']]);
 assert.ok(TD.waveQueue(8,13).includes('anchor'));assert.ok(TD.waveQueue(17,13).includes('leech'));
 assert.equal(TD.restore(TD.checkpoint(s)).map,13);
});

test('Gear Relay boosts guardian damage only while a hero is within two tiles',()=>{
 const s=TD.create(13,{hero:'sora'});TD.moveHero(s,22);
 const plan=TD.deploymentPlan(s,'rift',23);assert.equal(plan.damage,45);assert.equal(s.gold,720);
 assert.equal(TD.place(s,'rift',23),'');const t=TD.towerAt(s,23);
 assert.equal(TD.stats(t,s).damage,45);assert.equal(TD.stats({type:'rift',level:1,cell:24},s).damage,36);
 TD.startWave(s);s.spawnQueue=[];s.hero.cooldown=99;
 const e={id:90,type:'scout',progress:5,hp:500,maxHp:500};s.enemies=[e];TD.step(s,.05);assert.equal(e.hp,455);
 TD.moveHero(s,79);t.cooldown=0;TD.step(s,.05);assert.equal(e.hp,419);assert.equal(TD.stats(t,s).damage,36);
});

test('Cog Revenant reduces successive direct hits by the same guardian but not alternating hits',()=>{
 const s=TD.create(0);s.gold=1000;TD.place(s,'blade',11);TD.place(s,'blade',12);TD.startWave(s);s.spawnQueue=[];
 const a=TD.towerAt(s,11),b=TD.towerAt(s,12),e={id:99,type:'cog',progress:1.7,hp:500,maxHp:500};s.enemies=[e];
 b.cooldown=99;TD.step(s,.05);assert.equal(e.hp,479);assert.ok(!TD.cogGuarded(e));
 a.cooldown=0;TD.step(s,.05);assert.ok(Math.abs(e.hp-465.35)<.001);assert.ok(TD.cogGuarded(e));
 a.cooldown=99;b.cooldown=0;TD.step(s,.05);assert.ok(Math.abs(e.hp-444.35)<.001);assert.ok(!TD.cogGuarded(e));
 assert.ok(TD.waveQueue(6,13).includes('cog'));assert.ok(TD.waveQueue(32,0,'survival').includes('cog'));
});

test('Harmony Harp marks once and bonus is consumed only by a different guardian',()=>{
 const s=TD.create(0);s.gold=1000;TD.place(s,'harp',11);TD.place(s,'blade',12);TD.startWave(s);s.spawnQueue=[];
 const a=TD.towerAt(s,11),b=TD.towerAt(s,12),e={id:98,type:'scout',progress:1.7,hp:500,maxHp:500};s.enemies=[e];b.cooldown=99;
 TD.step(s,.05);assert.equal(e.hp,480);assert.ok(TD.harpMarked(e));
 a.cooldown=0;TD.step(s,.05);assert.equal(e.hp,460);assert.ok(TD.harpMarked(e));
 a.cooldown=99;b.cooldown=0;TD.step(s,.05);assert.ok(Math.abs(e.hp-432.7)<.001);assert.ok(!TD.harpMarked(e));
 b.cooldown=0;TD.step(s,.05);assert.ok(Math.abs(e.hp-411.7)<.001);
});

test('Chronarch time lock counts distinct direct guardians and disables only nearby towers if not stopped',()=>{
 const s=TD.create(13);s.gold=3000;for(const cell of [23,11,31,79])assert.equal(TD.place(s,'blade',cell),'');
 TD.startWave(s);s.spawnQueue=[];for(const t of s.towers)t.cooldown=99;
 const e={id:99,type:'chronarch',progress:5,hp:650,maxHp:1000};s.enemies=[e];
 TD.step(s,.05);assert.ok(e.timeCharge>0);assert.deepEqual(e.timeSources,[]);
 const a=TD.towerAt(s,23),b=TD.towerAt(s,11),c=TD.towerAt(s,31);
 a.cooldown=0;TD.step(s,.05);assert.equal(e.timeSources.length,1);
 a.cooldown=0;TD.step(s,.05);assert.equal(e.timeSources.length,1);
 b.cooldown=0;c.cooldown=0;TD.step(s,.05);assert.equal(e.timeCharge,0);assert.ok(e.timeBroken);
 e.timeRecover=0;e.hp=300;for(const t of s.towers)t.cooldown=99;TD.step(s,.05);assert.ok(e.timeCharge>0);
 e.timeCharge=.01;TD.step(s,.05);assert.ok(a.timeLock>2);assert.ok(!TD.towerAt(s,79).timeLock);
 const old=a.cooldown;TD.step(s,.05);assert.equal(a.cooldown,old);
 assert.ok(TD.waveQueue(24,13).includes('chronarch'));assert.ok(TD.waveQueue(32,0,'survival').includes('chronarch'));
});

test('Clockwork Court direct fixed trial wins at full shrine health and breaks genuine time locks',()=>{
 const s=TD.createClockworkTrial();assert.equal(s.hero.type,'sora');assert.equal(s.gold,1680);assert.equal(s.hero.cell,22);
 for(const [type,cell] of [['nova',24],['frost',21],['blade',33],['spirit',34],['tide',46],['spirit',47],['nova',55]])assert.equal(TD.place(s,type,cell),'');
 for(let w=1;w<=3;w++){
  if(w>1)for(const t of [...s.towers].reverse())if(t.type!=='sun'&&t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  assert.ok(TD.startWave(s));for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);const e=s.enemies.find(e=>e.type==='chronarch');if(e&&s.hero.skillCd<=0&&!e.timeCharge){const q=TD.point(s,e);TD.heroSkill(s,Math.floor(q.y)*10+Math.floor(q.x));}}
  assert.equal(s.phase,w===3?'won':'build');
 }
 assert.equal(s.lives,15);assert.equal(s.practiceStats.chronarchs,1);assert.equal(s.practiceStats.timeLocksBroken,2);assert.ok(TD.practiceObjective(s).complete);assert.equal(TD.checkpoint(s),null);
});

test('Clockwork Bastion all 24 waves are winnable on Story and Elite with actual purchases, Sora and relics',()=>{
 for(const difficulty of ['normal','hard']){
  const s=TD.create(13,{difficulty,hero:'sora',talents:{power:1,wealth:1,sanctuary:1}});TD.moveHero(s,22);
  for(const [type,cell] of [['rift',23],['harp',34],['frost',31],['spirit',11],['sun',21]])assert.equal(TD.place(s,type,cell),'');
  const buyCoverage=type=>{const cells=Array.from({length:80},(_,i)=>i).filter(i=>!s.pathSet.has(i)&&!TD.towerAt(s,i)).sort((a,b)=>TD.deploymentPlan(s,type,b).covered.length-TD.deploymentPlan(s,type,a).covered.length);return TD.place(s,type,cells[0]);};
  for(let w=1;w<=s.totalWaves;w++){
   if(s.relicChoices.length)TD.chooseRelic(s,s.relicChoices.includes('fury')?'fury':s.relicChoices[0]);
   if(w>1){for(const type of ['nova','thunder','flame','tide'])if(!s.towers.some(t=>t.type===type)&&s.gold>=TD.TOWERS[type].cost)assert.equal(buyCoverage(type),'');
    for(const t of s.towers)if(t.level<5&&s.gold>=TD.upgradeCost(t)){if(t.level===3&&!t.spec)TD.specialize(s,t.cell,['nova','thunder'].includes(t.type)?'spread':'focus');assert.equal(TD.upgrade(s,t.cell),'');}
    while(s.gold>=125&&s.towers.length<24)if(buyCoverage('spirit'))break;
   }
   assert.equal(TD.startWave(s),true);let n=0;while(s.phase==='wave'&&n++<40000){TD.step(s,.05);const e=s.enemies.find(e=>TD.isBoss(e.type))||s.enemies[0];if(e&&s.hero.skillCd<=0&&(s.enemies.length>=3||TD.isBoss(e.type))){const q=TD.point(s,e);TD.heroSkill(s,Math.floor(q.y)*10+Math.floor(q.x));}}
   assert.ok(n<40000);assert.ok(s.gold>=0);
   if(w<s.totalWaves)assert.equal(s.phase,'build');
  }
  assert.equal(s.phase,'won');assert.equal(s.wave,24);assert.equal(s.lives,difficulty==='normal'?s.maxLives:11);assert.equal(TD.stars(s),3);assert.ok(s.kills>700);assert.equal(s.hero.level,5);
 }
});

test('Hourglass Sprite telegraphs and dashes periodically but slowing cancels the dash',()=>{
 const s=TD.create(0);TD.startWave(s);s.spawnQueue=[];const e={id:99,type:'hourglass',hp:500,maxHp:500,progress:0,hourCycle:3.21};s.enemies=[e];
 TD.step(s,.05);assert.ok(TD.hourglassCharging(e));const normal=e.progress;
 e.hourCycle=3.99;TD.step(s,.05);assert.ok(TD.hourglassSurging(e));assert.ok(Math.abs(e.progress-normal-1.25*1.65*.05)<1e-6);
 const before=e.progress;e.slow=2;TD.step(s,.05);assert.ok(!TD.hourglassSurging(e));assert.equal(e.hourDash,0);assert.ok(Math.abs(e.progress-before-1.25*.58*.05)<1e-6);
 e.hourCycle=3.99;TD.step(s,.05);assert.ok(!TD.hourglassSurging(e));
 assert.ok(TD.waveQueue(7,13).includes('hourglass'));assert.ok(TD.waveQueue(34,0,'survival').includes('hourglass'));
});

test('Hourglass Run fixed kit wins with distinct canceled dashes and no campaign save',()=>{
 const s=TD.create(13,{mode:'practice',scenario:'hourglassRun',fixedKit:true});assert.equal(s.hero.type,'yuki');assert.equal(s.gold,1800);assert.equal(TD.moveHero(s,22),'');
 for(const [kind,cell] of [['frost',31],['frost',23],['spirit',34],['nova',46],['sun',47],['spirit',55],['rift',75],['harp',77]])assert.equal(TD.place(s,kind,cell),'');
 for(let w=1;w<=3;w++){
  if(w>1)for(const t of [...s.towers].reverse())if(!['sun','frost'].includes(t.type)&&t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  assert.ok(TD.startWave(s));for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);const e=s.enemies.find(e=>e.type==='hourglass'&&e.hourCycle>=3.2&&!e.hourCounted)||s.enemies.find(e=>e.type==='boss');if(e&&s.hero.skillCd<=0){const q=TD.point(s,e);TD.heroSkill(s,Math.floor(q.y)*10+Math.floor(q.x));}}
  assert.equal(s.phase,w===3?'won':'build');
 }
 assert.equal(s.lives,15);assert.equal(s.practiceStats.hourglasses,6);assert.equal(s.practiceStats.hourStopped,5);assert.ok(TD.practiceObjective(s).complete);assert.equal(TD.checkpoint(s),null);
});

test('Hero relocation preview counts actual deployed Gear Relay guardians without moving or writing',()=>{
 const s=TD.create(13,{hero:'sora'});TD.moveHero(s,22);for(const cell of [23,46,75])assert.equal(TD.place(s,'blade',cell),'');
 const before=TD.checkpointJSON(s);assert.equal(TD.heroRelayCountAt(s,22),1);assert.equal(TD.heroRelayCountAt(s,55),2);assert.equal(TD.heroRelayCountAt(s,0),0);assert.equal(TD.checkpointJSON(s),before);
 TD.moveHero(s,55);assert.equal(TD.heroRelayCountAt(s,s.hero.cell),2);assert.ok(!TD.relayActive(s,23));assert.ok(TD.relayActive(s,46));assert.ok(TD.relayActive(s,75));
});

test('Tempo Dial shortens real temporary push resistance without bypassing shield immunity',()=>{
 const s=TD.create(0);s.gold=1000;TD.place(s,'gale',11);TD.place(s,'dial',12);TD.startWave(s);s.spawnQueue=[];
 const gale=TD.towerAt(s,11),dial=TD.towerAt(s,12),e={id:99,type:'scout',progress:1.65,hp:500,maxHp:500};s.enemies=[e];dial.cooldown=99;
 TD.step(s,.05);assert.ok(e.pushGuard>2.9);gale.cooldown=99;dial.cooldown=0;TD.step(s,.05);assert.ok(e.pushGuard>1.6&&e.pushGuard<1.8);
 dial.cooldown=0;TD.step(s,.05);assert.ok(e.pushGuard>.3&&e.pushGuard<.6);
 dial.cooldown=0;TD.step(s,.05);assert.equal(e.pushGuard,0);
 e.progress=1.65;gale.cooldown=0;dial.cooldown=99;TD.step(s,.05);assert.ok(e.progress<1.65);assert.ok(e.pushGuard>0);
 e.type='anchor';e.shield=500;e.pushGuard=0;e.progress=1.65;gale.cooldown=0;dial.cooldown=0;TD.step(s,.05);assert.ok(e.progress>1.65);assert.ok(TD.anchored(e));
});

test('Celestial Archive unique fifteenth route, three valid path sites and full boss forecast',()=>{
 const s=TD.create(14);assert.equal(s.totalWaves,26);assert.equal(s.gold,760);
 assert.ok(TD.MAPS[14].pathTerrain.cells.every(i=>s.pathSet.has(i)));
 assert.deepEqual(TD.campaignBosses(14).map(x=>[x.wave,x.type]),[[13,'tempest'],[20,'chronarch'],[26,'archivist']]);
 assert.ok(TD.waveQueue(8,14).includes('cog'));assert.ok(TD.waveQueue(19,14).includes('hourglass'));
 assert.equal(TD.restore(TD.checkpoint(s)).map,14);
});

test('Scriptorium Sigil boosts actual basic hero attacks, not the skill or its cooldown',()=>{
 const s=TD.create(14,{hero:'akira'});TD.moveHero(s,22);const h=s.hero,base=TD.heroCombatStats(h);
 assert.equal(TD.heroAttackFactorAt(s,22),1.3);assert.equal(TD.heroCombatStats(h,s).skillDamage,base.skillDamage);assert.equal(TD.heroCombatStats(h,s).skillCooldown,base.skillCooldown);
 TD.startWave(s);s.spawnQueue=[];const e={id:70,type:'scout',progress:3,hp:500,maxHp:500};s.enemies=[e];h.cooldown=0;
 TD.step(s,.05);assert.ok(Math.abs(e.hp-458.4)<.001);
 TD.moveHero(s,23);h.cooldown=0;TD.step(s,.05);assert.ok(Math.abs(e.hp-426.4)<.001);assert.equal(TD.heroAttackFactorAt(s,23),1);
});

test('Ink Shade guardian damage veil disperses permanently after two normal hero attacks',()=>{
 const s=TD.create(0,{hero:'akira'});TD.moveHero(s,22);s.gold=1000;TD.place(s,'blade',11);TD.startWave(s);s.spawnQueue=[];
 const h=s.hero,t=TD.towerAt(s,11),e={id:70,type:'ink',hp:500,maxHp:500,progress:1.5};s.enemies=[e];h.cooldown=99;t.cooldown=0;
 TD.step(s,.05);assert.ok(TD.inkVeiled(e));assert.ok(Math.abs(e.hp-487.4)<.001);
 t.cooldown=99;h.cooldown=0;TD.step(s,.05);assert.ok(TD.inkVeiled(e));assert.equal(e.inkHits,1);
 h.cooldown=0;TD.step(s,.05);assert.ok(!TD.inkVeiled(e));assert.equal(e.inkHits,2);
 h.cooldown=99;t.cooldown=0;const before=e.hp;TD.step(s,.05);assert.ok(Math.abs(before-e.hp-21)<.001);
 assert.ok(TD.waveQueue(6,14).includes('ink'));assert.ok(TD.waveQueue(36,0,'survival').includes('ink'));
});

test('Archivist seal requires two normal hero attacks and failed seal pauses only skill recovery',()=>{
 const s=TD.create(0,{hero:'akira'});TD.moveHero(s,22);TD.startWave(s);s.spawnQueue=[];const h=s.hero,e={id:99,type:'archivist',progress:1.7,hp:650,maxHp:1000};s.enemies=[e];h.cooldown=99;
 TD.step(s,.05);assert.ok(e.studyCharge>0);h.cooldown=0;TD.step(s,.05);assert.equal(e.studyHits,1);
 h.cooldown=0;TD.step(s,.05);assert.equal(e.studyCharge,0);assert.ok(e.studyBroken);
 e.hp=300;e.studyRecover=0;h.cooldown=99;TD.step(s,.05);assert.ok(e.studyCharge>0);e.studyCharge=.01;TD.step(s,.05);assert.ok(h.sealTime>=4);
 h.skillCd=10;h.cooldown=0;const before=e.hp;TD.step(s,.05);assert.ok(e.hp<before);assert.equal(h.skillCd,10);assert.equal(TD.heroRecovery(s),0);
 assert.equal(TD.moveHero(s,23),'');h.sealTime=.01;TD.step(s,.05);assert.ok(h.skillCd<10);
 assert.ok(TD.waveQueue(26,14).includes('archivist'));assert.ok(TD.waveQueue(43,0,'survival').includes('archivist'));
});

test('Runic Quill marks next normal hero hit once, but active skill does not consume it',()=>{
 const s=TD.create(0,{hero:'akira'});TD.moveHero(s,22);s.gold=1000;TD.place(s,'quill',11);TD.startWave(s);s.spawnQueue=[];
 const h=s.hero,t=TD.towerAt(s,11),e={id:70,type:'scout',hp:500,maxHp:500,progress:1.5};s.enemies=[e];h.cooldown=99;t.cooldown=0;
 TD.step(s,.05);assert.equal(e.hp,482);assert.ok(TD.scribeMarked(e));
 t.cooldown=99;h.cooldown=0;TD.step(s,.05);assert.ok(Math.abs(e.hp-437.2)<.001);assert.ok(!TD.scribeMarked(e));
 h.cooldown=0;const old=e.hp;TD.step(s,.05);assert.ok(Math.abs(old-e.hp-32)<.001);
 h.cooldown=99;t.cooldown=0;TD.step(s,.05);assert.ok(TD.scribeMarked(e));
 TD.heroSkill(s,22);assert.ok(TD.scribeMarked(e));
});

test('Archive Court full fixed kit clears both seals with normal hero attacks and no campaign writes',()=>{
 const s=TD.createArchiveTrial();assert.equal(s.hero.type,'ren');assert.equal(s.hero.cell,22);assert.equal(s.gold,1825);
 for(const [type,cell] of [['frost',21],['blade',33],['spirit',35],['spirit',47],['nova',55]])assert.equal(TD.place(s,type,cell),'');
 for(let w=1;w<=3;w++){
  if(w>1)for(const t of [...s.towers].reverse())if(t.type!=='sun'&&t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  assert.ok(TD.startWave(s));for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);const e=s.enemies.find(e=>e.type==='archivist')||s.enemies.find(e=>e.type==='ink')||s.enemies[0];if(e){const q=TD.point(s,e),cell=Math.floor(q.y)*10+Math.floor(q.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&e.type!=='archivist'&&s.enemies.length>=2)TD.heroSkill(s,cell);}}
  assert.equal(s.phase,w===3?'won':'build');
 }
 assert.equal(s.lives,15);assert.equal(s.practiceStats.archivists,1);assert.equal(s.practiceStats.archiveSealsBroken,2);assert.ok(TD.practiceObjective(s).complete);assert.equal(TD.checkpoint(s),null);
});

test('Celestial Archive all 26 waves clear on Story and Elite with normal hero attacks and paid formation',()=>{
 const buyCoverage=(s,type)=>{const cells=Array.from({length:80},(_,i)=>i).filter(i=>!s.pathSet.has(i)&&!TD.towerAt(s,i)).sort((a,b)=>TD.deploymentPlan(s,type,b).covered.length-TD.deploymentPlan(s,type,a).covered.length);return TD.place(s,type,cells[0]);};
 for(const difficulty of ['normal','hard']){
  const s=TD.create(14,{difficulty,hero:'ren',talents:{power:1,wealth:1,sanctuary:1}});TD.moveHero(s,22);
  for(const [type,cell] of [['quill',23],['frost',31],['spirit',13],['nova',43],['sun',33]])assert.equal(TD.place(s,type,cell),'');
  for(let w=1;w<=s.totalWaves;w++){
   if(s.relicChoices.length)TD.chooseRelic(s,s.lives<s.maxLives-2&&s.relicChoices.includes('ward')?'ward':s.relicChoices.includes('fury')?'fury':s.relicChoices[0]);
   if(w>1){
    for(const type of ['rift','thunder','flame','tide','harp'])if(!s.towers.some(t=>t.type===type)&&s.gold>=TD.TOWERS[type].cost)assert.equal(buyCoverage(s,type),'');
    if(w<=12)while(s.gold>=125&&s.towers.length<14)if(buyCoverage(s,s.towers.length%3===0?'frost':'spirit'))break;
    for(const t of s.towers)if(t.level<5&&s.gold>=TD.upgradeCost(t)){if(t.level===3&&!t.spec)TD.specialize(s,t.cell,['nova','thunder'].includes(t.type)?'spread':'focus');TD.upgrade(s,t.cell);}
    while(s.gold>=125&&s.towers.length<25)if(buyCoverage(s,'spirit'))break;
   }
   TD.startWave(s);let n=0;while(s.phase==='wave'&&n++<40000){TD.step(s,.05);const e=s.enemies.find(e=>TD.isBoss(e.type))||s.enemies.find(e=>e.type==='ink')||s.enemies[0];if(e){const p=TD.point(s,e),cell=Math.floor(p.y)*10+Math.floor(p.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&(s.enemies.length>=3||TD.isBoss(e.type))&&!(e.studyCharge>0))TD.heroSkill(s,cell);}}
   assert.ok(n<40000);assert.ok(s.gold>=0);if(w<s.totalWaves)assert.equal(s.phase,'build');
  }
  assert.equal(s.phase,'won');assert.equal(s.wave,26);assert.equal(s.lives,s.maxLives);assert.equal(TD.stars(s),3);assert.ok(s.kills>800);
 }
});

test('Null Scribe clears damage marks on nearby ordinary allies but freeze stops pulse and bosses remain marked',()=>{
 const s=TD.create(0);TD.startWave(s);s.spawnQueue=[];
 const n={id:70,type:'nullscribe',progress:1.5,hp:500,maxHp:500,nullCooldown:.01};
 const a={id:71,type:'scout',progress:1.7,hp:500,maxHp:500,stormMark:3,harpTime:3,scribeTime:3,etcherTime:3,slow:1.5,burn:1,burnDps:1};
 const b={id:72,type:'boss',progress:1.6,hp:500,maxHp:500,stormMark:3,harpTime:3,etcherTime:3};
 const c={id:73,type:'scout',progress:5,hp:500,maxHp:500,stormMark:3};s.enemies=[n,a,b,c];
 TD.step(s,.05);assert.equal(a.stormMark,0);assert.equal(a.harpTime,0);assert.equal(a.scribeTime,0);assert.equal(a.etcherTime,0);assert.ok(a.slow>0&&a.burn>0);assert.ok(b.stormMark>0&&b.etcherTime>0&&c.stormMark>0);assert.ok(TD.nullPulsing(n));
 n.freeze=1;n.nullCooldown=.01;a.stormMark=3;TD.step(s,.05);assert.ok(a.stormMark>0);
 assert.ok(TD.waveQueue(9,14).includes('nullscribe'));assert.ok(TD.waveQueue(44,0,'survival').includes('nullscribe'));
});

test('Opal Cathedral Scribes cleanse Moon Etcher marks without returning expended Opal Wards, unless silenced',()=>{
 const s=TD.create(23);assert.ok(TD.nullScribesInMode(23,'campaign'));for(const w of [14,30,38])assert.ok(TD.waveQueue(w,23).includes('nullscribe'));
 TD.startWave(s);s.spawnQueue=[];const n={id:70,type:'nullscribe',progress:1.5,hp:500,maxHp:500,nullCooldown:.01};
 const a={id:71,type:'opal',progress:1.6,hp:500,maxHp:500,etcherTime:3,opalWardSpent:true};
 s.enemies=[n,a];TD.step(s,.05);assert.equal(a.etcherTime,0);assert.equal(TD.opalWarded(a),false);assert.ok(TD.nullPulsing(n));
 n.sealMuted=1;n.nullCooldown=.01;a.etcherTime=3;TD.step(s,.05);assert.ok(a.etcherTime>0);assert.equal(TD.opalWarded(a),false);
});
test('Scribes priority attacks actual Null Scribes first and persists when saved',()=>{
 const s=TD.create(14);TD.place(s,'blade',13);assert.equal(TD.setTarget(s,13,'nullscribe'),true);
 const restored=TD.restore(TD.checkpoint(s));assert.equal(TD.towerAt(restored,13).target,'nullscribe');
 TD.startWave(s);s.spawnQueue=[];const a={id:70,type:'scout',progress:2.2,hp:500,maxHp:500},b={id:71,type:'nullscribe',progress:1.65,hp:500,maxHp:500};s.enemies=[a,b];
 TD.step(s,.05);assert.equal(a.hp,500);assert.ok(b.hp<500);
 b.hp=0;TD.towerAt(s,13).cooldown=0;TD.step(s,.05);assert.ok(a.hp<500);
});

test('Silent Archive fixed kit wins with four distinct Null Scribes frozen by Yuki',()=>{
 const s=TD.create(14,{mode:'practice',scenario:'silentArchive',fixedKit:true});assert.equal(s.hero.type,'yuki');assert.equal(s.gold,1950);TD.moveHero(s,79);
 for(const [type,cell] of [['frost',31],['quill',23],['harp',33],['spirit',35],['nova',43],['spirit',47],['tide',55]])assert.equal(TD.place(s,type,cell),'');
 for(let w=1;w<=3;w++){
  if(w>1)for(const t of [...s.towers].reverse())if(t.type!=='sun'&&t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  assert.ok(TD.startWave(s));for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);const es=s.enemies.filter(e=>e.type==='nullscribe'&&!e.scribeFrozen),e=es.length>=2?es[0]:s.enemies.find(e=>e.type==='boss');if(e&&s.hero.skillCd<=0){const q=TD.point(s,e);TD.heroSkill(s,Math.floor(q.y)*10+Math.floor(q.x));}}
  assert.equal(s.phase,w===3?'won':'build');
 }
 assert.equal(s.lives,15);assert.equal(s.practiceStats.nullScribes,6);assert.equal(s.practiceStats.frozenScribes,4);assert.ok(TD.practiceObjective(s).complete);assert.equal(TD.checkpoint(s),null);
});

test('Seal Monk silences Binder, Leech and Null Scribe without muting bosses',()=>{
 const s=TD.create(0,{hero:'akira'});s.hero.cell=22;s.hero.cooldown=99;s.gold=1000;TD.place(s,'exorcist',11);TD.startWave(s);s.spawnQueue=[];
 const t=TD.towerAt(s,11),e={id:70,type:'binder',progress:1.5,hp:500,maxHp:500};s.enemies=[e];s.hero.cooldown=99;
 assert.ok(TD.binding(e));TD.step(s,.05);assert.ok(TD.sealMuted(e));assert.ok(!TD.binding(e));
 e.type='leech';e.sealMuted=0;t.cooldown=0;TD.step(s,.05);assert.ok(!TD.leechActive(e));
 e.type='nullscribe';e.sealMuted=0;e.nullCooldown=.01;t.cooldown=0;const a={id:71,type:'scout',progress:1.2,hp:500,maxHp:500,harpTime:3};s.enemies=[e,a];TD.step(s,.05);assert.ok(TD.sealMuted(e));assert.ok(a.harpTime>0);
 e.sealMuted=0;t.cooldown=99;TD.step(s,.05);assert.equal(a.harpTime,0);
 e.type='boss';e.sealMuted=0;t.cooldown=0;TD.step(s,.05);assert.ok(!TD.sealMuted(e));
});

test('Lattice Sentinel formation reduces actual hits only near ordinary escorts and not while frozen',()=>{
 const s=TD.create(0,{hero:'akira'});TD.place(s,'blade',11);TD.startWave(s);s.spawnQueue=[];s.hero.cooldown=99;
 const e={id:70,type:'lattice',progress:1.5,hp:500,maxHp:500},a={id:71,type:'scout',progress:1.2,hp:500,maxHp:500};s.enemies=[e,a];const t=TD.towerAt(s,11);
 assert.ok(TD.latticeGuarded(s,e));t.cooldown=0;TD.step(s,.05);assert.ok(Math.abs(e.hp-484.25)<.001,e.hp);
 a.progress=7;t.cooldown=0;let old=e.hp;TD.step(s,.05);assert.ok(Math.abs(old-e.hp-21)<.001);assert.equal(TD.latticeGuarded(s,e),false);
 a.progress=e.progress-.3;e.freeze=1;t.cooldown=0;old=e.hp;TD.step(s,.05);assert.ok(Math.abs(old-e.hp-21)<.001);assert.equal(TD.latticeGuarded(s,e),false);
 e.freeze=0;a.type='boss';assert.equal(TD.latticeGuarded(s,e),false);
 assert.ok(TD.waveQueue(7,14).includes('lattice'));assert.ok(TD.waveQueue(45,0,'survival').includes('lattice'));
});

test('Glacier Ronin actual hits deal 50% extra to already slowed or frozen foes only',()=>{
 const s=TD.create(0,{hero:'akira'});TD.place(s,'glacier',11);TD.startWave(s);s.spawnQueue=[];s.hero.cooldown=99;
 const e={id:70,type:'scout',hp:500,maxHp:500,progress:1.5};s.enemies=[e];const t=TD.towerAt(s,11);
 t.cooldown=0;TD.step(s,.05);assert.equal(e.hp,472);assert.ok(!(e.slow>0));
 t.cooldown=0;e.slow=2;let old=e.hp;TD.step(s,.05);assert.equal(old-e.hp,42);
 t.cooldown=0;e.slow=0;e.freeze=2;old=e.hp;TD.step(s,.05);assert.equal(old-e.hp,42);
 t.cooldown=0;e.freeze=0;old=e.hp;TD.step(s,.05);assert.equal(old-e.hp,28);
});

test('Frostspire Citadel sixteenth map route and terrain are unique and valid',()=>{
 const s=TD.create(15);assert.equal(s.totalWaves,28);assert.equal(s.gold,800);assert.equal(s.pathSet.size,s.path.length);
 assert.equal(TD.MAPS[15].name,'Frostspire Citadel');
 for(const cell of TD.MAPS[15].pathTerrain.cells)assert.ok(s.pathSet.has(cell),cell);
 for(const cell of TD.MAPS[15].buildTerrain.cells)assert.ok(!s.pathSet.has(cell),cell);
 assert.ok(TD.waveQueue(7,15).includes('lattice'));assert.ok(TD.campaignBosses(15).some(x=>x.type==='archivist'));
});

test('Frostspire Monarch shield ward broken by real Rift Hammer hit; missed ward summons two Lattice escorts',()=>{
 const s=TD.create(0);s.gold=1000;TD.place(s,'rift',11);TD.startWave(s);s.spawnQueue=[];
 const e={id:70,type:'monarch',progress:1.5,hp:650,maxHp:1000,shield:0};s.enemies=[e];const t=TD.towerAt(s,11);t.cooldown=99;
 TD.step(s,.05);assert.equal(e.crystalCharge,3.4);assert.equal(e.shield,120);e.shield=10;t.cooldown=0;TD.step(s,.05);TD.step(s,.05);
 assert.equal(e.shield,0);assert.ok(e.crystalBroken);assert.equal(e.crystalCharge,0);assert.equal(s.enemies.length,1);
 e.hp=300;e.crystalRecover=0;t.cooldown=99;TD.step(s,.05);assert.equal(e.shield,120);e.crystalCharge=.01;TD.step(s,.05);
 assert.equal(e.shield,0);assert.equal(e.crystalBroken,false);assert.equal(s.enemies.filter(a=>a.type==='lattice').length,2);
 assert.equal(TD.waveQueue(28,15).at(-1),'monarch');assert.equal(TD.waveQueue(44,0,'survival').at(-1),'monarch');
});

test('Frostspire Court fixed kit clears both wards and all three waves with full shrine',()=>{
 const s=TD.createFrostspireTrial();assert.equal(s.hero.type,'yuki');assert.equal(s.gold,1940);
 for(const [type,cell] of [['frost',43],['rift',41],['rift',31],['prism',45],['glacier',35],['spirit',13],['nova',27]])assert.equal(TD.place(s,type,cell),'');
 for(let w=1;w<=3;w++){
  if(w>1)for(const t of [...s.towers].reverse())if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  assert.ok(TD.startWave(s));for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);const e=s.enemies.find(e=>e.type==='monarch')||s.enemies[0];if(e){const q=TD.point(s,e),cell=Math.floor(q.y)*10+Math.floor(q.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&s.enemies.length>=2)TD.heroSkill(s,cell);}}
  assert.equal(s.phase,w===3?'won':'build');
 }
 assert.equal(s.lives,15);assert.equal(s.practiceStats.monarchs,1);assert.equal(s.practiceStats.crystalWardsBroken,2);assert.ok(TD.practiceObjective(s).complete);assert.equal(TD.checkpoint(s),null);
});

test('Chilled target priority picks a real frozen foe for Glacier Ronin and survives checkpoint',()=>{
 const s=TD.create(0);TD.place(s,'glacier',11);assert.ok(TD.setTarget(s,11,'chilled'));
 TD.place(s,'blade',12);assert.equal(TD.setTarget(s,12,'chilled'),false);
 const r=TD.restore(TD.checkpoint(s));assert.equal(TD.towerAt(r,11).target,'chilled');
 TD.startWave(s);s.spawnQueue=[];const a={id:70,type:'scout',progress:1.8,hp:500,maxHp:500},b={id:71,type:'scout',progress:1.5,hp:500,maxHp:500,freeze:1};s.enemies=[a,b];
 TD.towerAt(s,12).cooldown=99;TD.step(s,.05);assert.equal(a.hp,500);assert.equal(b.hp,458);
 b.freeze=0;TD.towerAt(s,11).cooldown=0;TD.step(s,.05);assert.equal(a.hp,472);
});

test('Frostspire full 28-wave Story Yuki and Elite Ren reference defenses finish with full shrine',()=>{
 for(const [difficulty,hero,first] of [['normal','yuki','rift'],['hard','ren','spirit']]){
  const s=TD.create(15,{difficulty,hero,talents:{power:1,wealth:1,sanctuary:1}});TD.moveHero(s,32);
  const buy=type=>{const cells=Array.from({length:80},(_,i)=>i).filter(i=>!s.pathSet.has(i)&&!TD.towerAt(s,i)).sort((a,b)=>TD.deploymentPlan(s,type,b).covered.length-TD.deploymentPlan(s,type,a).covered.length);return TD.place(s,type,cells[0]);};
  for(const [type,cell] of [[first,51],['prism',53],['glacier',33],['frost',43],['spirit',31],['sun',41]])assert.equal(TD.place(s,type,cell),'');
  for(let w=1;w<=s.totalWaves;w++){
   if(s.relicChoices.length)TD.chooseRelic(s,s.lives<s.maxLives-2&&s.relicChoices.includes('ward')?'ward':s.relicChoices.includes('fury')?'fury':s.relicChoices[0]);
   if(w>1){
    for(const type of (hero==='yuki'?['thunder','flame','tide','harp','nova']:['thunder','flame','tide','harp','nova','rift']))if(!s.towers.some(t=>t.type===type)&&s.gold>=TD.TOWERS[type].cost)assert.equal(buy(type),'');
    if(w<=12)while(s.gold>=(hero==='yuki'?145:125)&&s.towers.length<14)if(buy(s.towers.length%3===0?'frost':hero==='yuki'?'glacier':'spirit'))break;
    for(const t of s.towers)if(t.level<5&&s.gold>=TD.upgradeCost(t)){if(t.level===3&&!t.spec)TD.specialize(s,t.cell,['nova','thunder'].includes(t.type)?'spread':'focus');TD.upgrade(s,t.cell);}
    while(s.gold>=125&&s.towers.length<25)if(buy('spirit'))break;
   }
   for(const t of s.towers)if(t.type==='glacier')TD.setTarget(s,t.cell,'chilled');
   assert.ok(TD.startWave(s));let n=0;while(s.phase==='wave'&&n++<40000){TD.step(s,.05);const e=s.enemies.find(e=>TD.isBoss(e.type))||s.enemies.find(e=>e.type==='lattice')||s.enemies[0];if(e){const p=TD.point(s,e),cell=Math.floor(p.y)*10+Math.floor(p.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&(s.enemies.length>=3||TD.isBoss(e.type)))TD.heroSkill(s,cell);}}
   assert.ok(n<40000);assert.ok(s.gold>=0);if(w<s.totalWaves)assert.equal(s.phase,'build');
  }
  assert.equal(s.phase,'won');assert.equal(s.wave,28);assert.equal(s.lives,s.maxLives);assert.equal(TD.stars(s),3);assert.ok(s.kills>900);
 }
});

test('Chilled Formation full fixed drill wins with six distinct boosted Glacier hits',()=>{
 const s=TD.create(15,{mode:'practice',scenario:'chillFormation',fixedKit:true});TD.moveHero(s,32);
 for(const [type,cell] of [['frost',51],['glacier',53],['frost',31],['glacier',33],['frost',43],['glacier',41],['glacier',45],['frost',35],['glacier',13],['prism',27],['spirit',47]])assert.equal(TD.place(s,type,cell),'');
 for(let w=1;w<=3;w++){
  if(w>1)for(const t of [...s.towers].reverse())if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  for(const t of s.towers)if(t.type==='glacier')TD.setTarget(s,t.cell,'chilled');
  assert.ok(TD.startWave(s));for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);const e=s.enemies.find(e=>e.type==='lattice'&&!e.glacierCounted)||s.enemies.find(e=>TD.isBoss(e.type))||s.enemies[0];if(e){const q=TD.point(s,e),cell=Math.floor(q.y)*10+Math.floor(q.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&s.enemies.length>=2)TD.heroSkill(s,cell);}}
  assert.equal(s.phase,w===3?'won':'build');
 }
 assert.equal(s.lives,15);assert.equal(s.practiceStats.chilledLattice,6);assert.ok(TD.practiceObjective(s).complete);assert.equal(TD.checkpoint(s),null);
});

test('Read-only target preview matches actual priority, range and shot without mutating formation',()=>{
 const s=TD.create(0);TD.place(s,'glacier',11);TD.setTarget(s,11,'chilled');const t=TD.towerAt(s,11);
 assert.equal(TD.guardianTargetPreview(s,t),null);TD.startWave(s);s.spawnQueue=[];
 const a={id:70,type:'scout',progress:1.8,hp:500,maxHp:500},b={id:71,type:'swift',progress:1.5,hp:500,maxHp:500,freeze:1},c={id:72,type:'boss',progress:8,hp:500,maxHp:500};s.enemies=[a,b,c];
 const before=JSON.stringify(s);assert.deepEqual(TD.guardianTargetPreview(s,t),{count:2,type:'swift'});assert.equal(JSON.stringify(s),before);
 TD.step(s,.05);assert.equal(b.hp,458);assert.equal(a.hp,500);
 TD.setTarget(s,11,'first');assert.deepEqual(TD.guardianTargetPreview(s,t),{count:2,type:'scout'});
});

test('Rime Shell reduces actual hits when chilled, with fire removing cold armor',()=>{
 const s=TD.create(0,{hero:'akira'});TD.place(s,'blade',11);TD.startWave(s);s.spawnQueue=[];s.hero.cooldown=99;
 const e={id:700,type:'rime',progress:1.5,hp:500,maxHp:500,slow:2,freeze:0,burn:0};s.enemies=[e];const t=TD.towerAt(s,11);
 const shoot=()=>{t.cooldown=0;const before=e.hp;TD.step(s,.05);return before-e.hp;};
 assert.ok(TD.rimeGuarded(e));assert.ok(Math.abs(shoot()-13.65)<.001);
 e.slow=0;e.freeze=1;assert.ok(Math.abs(shoot()-13.65)<.001);
 e.burn=2;e.burnDps=0;assert.equal(TD.rimeGuarded(e),false);assert.ok(Math.abs(shoot()-21)<.001);
 e.burn=0;e.freeze=0;assert.equal(TD.rimeGuarded(e),false);assert.ok(Math.abs(shoot()-21)<.001);
 assert.ok(TD.waveQueue(47,0,'survival').includes('rime'));assert.ok(!TD.waveQueue(43,0,'survival').includes('rime'));
});

test('Cinder Duelist boosts actual direct hits against burning enemies and leaves burn intact',()=>{
 const s=TD.create(0,{hero:'akira'});assert.equal(TD.place(s,'cinderblade',11),'');assert.equal(s.gold,95);
 const restored=TD.restore(TD.checkpoint(s));assert.equal(TD.towerAt(restored,11).type,'cinderblade');
 TD.startWave(s);s.spawnQueue=[];s.hero.cooldown=99;
 const e={id:701,type:'rime',progress:1.5,hp:500,maxHp:500,slow:0,freeze:0,burn:0};s.enemies=[e];const t=TD.towerAt(s,11);
 t.cooldown=0;TD.step(s,.05);assert.equal(e.hp,470);
 e.burn=2;e.burnDps=0;e.slow=1;t.cooldown=0;TD.step(s,.05);assert.equal(e.hp,426.5);assert.ok(e.burn>1.9);
 e.burn=0;t.cooldown=0;TD.step(s,.05);assert.equal(e.hp,407);assert.ok(TD.rimeGuarded(e));
});

test('Burning priority is exclusive to Cinder Duelist and selects a burning foe with First fallback',()=>{
 const s=TD.create(0,{hero:'akira'});TD.place(s,'cinderblade',11);TD.place(s,'blade',12);
 assert.ok(TD.setTarget(s,11,'burning'));assert.equal(TD.setTarget(s,12,'burning'),false);
 const r=TD.restore(TD.checkpoint(s));assert.equal(TD.towerAt(r,11).target,'burning');
 TD.startWave(s);s.spawnQueue=[];s.hero.cooldown=99;const a={id:70,type:'scout',progress:1.8,hp:500,maxHp:500},b={id:71,type:'scout',progress:1.5,hp:500,maxHp:500,burn:1,burnDps:0};s.enemies=[a,b];
 TD.towerAt(s,12).cooldown=99;assert.equal(TD.guardianTargetPreview(s,TD.towerAt(s,11)).type,'scout');TD.step(s,.05);assert.equal(a.hp,500);assert.equal(b.hp,456.5);
 b.burn=0;TD.towerAt(s,11).cooldown=0;TD.step(s,.05);assert.equal(a.hp,470);
});

test('Rime Forge full fixed drill wins with six distinct boosted Cinder hits',()=>{
 const s=TD.create(15,{mode:'practice',scenario:'rimeForge',fixedKit:true});TD.moveHero(s,32);
 for(const [type,cell] of [['flame',51],['cinderblade',53],['flame',31],['cinderblade',33],['frost',43],['cinderblade',41],['cinderblade',45],['phoenix',35],['cinderblade',13],['prism',27],['spirit',47]])assert.equal(TD.place(s,type,cell),'');
 for(let w=1;w<=3;w++){
  if(w>1)for(const t of [...s.towers].reverse())if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  for(const t of s.towers)if(t.type==='cinderblade')TD.setTarget(s,t.cell,'burning');
  assert.ok(TD.startWave(s));for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);const e=s.enemies.find(e=>e.type==='rime'&&!e.cinderCounted)||s.enemies.find(e=>TD.isBoss(e.type))||s.enemies[0];if(e){const q=TD.point(s,e),cell=Math.floor(q.y)*10+Math.floor(q.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&s.enemies.length>=2&&e.type!=='rime')TD.heroSkill(s,cell);}}
  assert.equal(s.phase,w===3?'won':'build');
 }
 assert.equal(s.lives,15);assert.equal(s.practiceStats.burningRime,6);assert.ok(TD.practiceObjective(s).complete);assert.equal(TD.checkpoint(s),null);
});

test('Rime Dragon interrupts on real Ember Witch attack, otherwise protects nearby ordinary escorts',()=>{
 const s=TD.create(0,{hero:'akira'});TD.place(s,'flame',11);TD.startWave(s);s.spawnQueue=[];s.hero.cooldown=99;
 const e={id:701,type:'rimedragon',progress:1.5,hp:650,maxHp:1000},a={id:702,type:'scout',progress:1.2,hp:500,maxHp:500},far={id:703,type:'scout',progress:7,hp:500,maxHp:500};
 s.enemies=[e,a,far];const t=TD.towerAt(s,11);t.cooldown=99;TD.step(s,.05);assert.equal(e.dragonCharge,3);
 t.cooldown=0;TD.step(s,.05);assert.ok(e.burn>0);assert.equal(e.dragonBroken,true);assert.equal(e.dragonCharge,0);
 e.hp=300;e.burn=0;e.dragonRecover=0;t.cooldown=99;TD.step(s,.05);assert.equal(e.dragonStage,2);e.dragonCharge=.01;TD.step(s,.05);
 assert.equal(e.dragonBroken,false);assert.ok(TD.dragonFrosted(a));assert.equal(TD.dragonFrosted(far),false);assert.equal(TD.dragonFrosted(e),false);
 a.burn=1;assert.equal(TD.dragonFrosted(a),false);
 const s2=TD.create(0,{hero:'akira'});TD.place(s2,'blade',11);TD.startWave(s2);s2.spawnQueue=[];s2.hero.cooldown=99;
 const escort={id:705,type:'scout',progress:1.5,hp:500,maxHp:500,dragonFrost:4};s2.enemies=[escort];
 const blade=TD.towerAt(s2,11);TD.step(s2,.05);assert.equal(escort.hp,484.25);escort.burn=1;escort.burnDps=0;blade.cooldown=0;TD.step(s2,.05);assert.equal(escort.hp,463.25);

 assert.ok(TD.isBoss('rimedragon'));assert.ok(TD.waveQueue(53,0,'survival').includes('rimedragon'));assert.ok(TD.waveQueue(45,0,'survival').includes('boss'));
});

test('Emberglass Palace route, terrain, monster waves and final Rime Dragon are playable',()=>{
 const s=TD.create(16,{hero:'akira'});assert.equal(s.totalWaves,30);assert.equal(s.gold,850);assert.equal(s.pathSet.size,s.path.length);
 for(const cell of TD.MAPS[16].pathTerrain.cells)assert.ok(s.pathSet.has(cell),cell);
 for(const cell of TD.MAPS[16].buildTerrain.cells)assert.ok(!s.pathSet.has(cell),cell);
 assert.ok(TD.waveQueue(29,16).includes('rime'));assert.deepEqual(TD.campaignBosses(16),[{wave:15,type:'monarch'},{wave:22,type:'chronarch'},{wave:30,type:'rimedragon'}]);
 assert.equal(TD.place(s,'cinderblade',32),'');assert.equal(TD.restore(TD.checkpoint(s)).map,16);
});

test('Emberglass Court full fixed kit wins with both Rime breaths interrupted',()=>{
 const s=TD.createEmberglassTrial();assert.equal(s.gold,2050);
 for(const [type,cell] of [['flame',35],['spirit',33],['frost',43],['spirit',57],['cinderblade',56],['spirit',77]])assert.equal(TD.place(s,type,cell),'');
 for(let w=1;w<=3;w++){
  if(w>1)for(const t of [...s.towers].reverse())if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  assert.ok(TD.startWave(s));for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);const e=s.enemies.find(e=>e.type==='rimedragon')||s.enemies[0];if(e){const q=TD.point(s,e),cell=Math.floor(q.y)*10+Math.floor(q.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&(e.type==='rimedragon'&&e.dragonCharge>0||s.enemies.length>=2))TD.heroSkill(s,cell);}}
  assert.equal(s.phase,w===3?'won':'build');
 }
 assert.equal(s.lives,15);assert.equal(s.practiceStats.rimeDragons,1);assert.equal(s.practiceStats.rimeBreathsBroken,2);assert.ok(TD.practiceObjective(s).complete);assert.equal(TD.checkpoint(s),null);
});

test('Emberglass full 30-wave Story Akira and Elite Ren reference defenses finish intact',()=>{
 for(const [difficulty,hero] of [['normal','akira'],['hard','ren']]){
  const s=TD.create(16,{difficulty,hero,talents:{power:1,wealth:1,sanctuary:1}});TD.moveHero(s,31);
  const buy=type=>{const cells=Array.from({length:80},(_,i)=>i).filter(i=>!s.pathSet.has(i)&&!TD.towerAt(s,i)).sort((a,b)=>TD.deploymentPlan(s,type,b).covered.length-TD.deploymentPlan(s,type,a).covered.length);return TD.place(s,type,cells[0]);};
  for(const [type,cell] of [['flame',32],['cinderblade',42],['spirit',33],['frost',43],['prism',35],['sun',52]])assert.equal(TD.place(s,type,cell),'');
  for(let w=1;w<=s.totalWaves;w++){
   if(s.relicChoices.length)TD.chooseRelic(s,s.lives<s.maxLives-2&&s.relicChoices.includes('ward')?'ward':s.relicChoices.includes('fury')?'fury':s.relicChoices[0]);
   if(w>1){
    for(const type of ['thunder','phoenix','tide','harp','nova','rift'])if(!s.towers.some(t=>t.type===type)&&s.gold>=TD.TOWERS[type].cost)assert.equal(buy(type),'');
    if(w<=12)while(s.gold>=150&&s.towers.length<14)if(buy(s.towers.length%3===0?'frost':hero==='akira'?'cinderblade':'spirit'))break;
    for(const t of s.towers)if(t.level<5&&s.gold>=TD.upgradeCost(t)){if(t.level===3&&!t.spec)TD.specialize(s,t.cell,['nova','thunder'].includes(t.type)?'spread':'focus');TD.upgrade(s,t.cell);}
    while(s.gold>=125&&s.towers.length<25)if(buy('spirit'))break;
   }
   for(const t of s.towers)if(t.type==='cinderblade')TD.setTarget(s,t.cell,'burning');
   assert.ok(TD.startWave(s));let n=0;while(s.phase==='wave'&&n++<40000){TD.step(s,.05);const e=s.enemies.find(e=>TD.isBoss(e.type))||s.enemies.find(e=>e.type==='rime')||s.enemies[0];if(e){const p=TD.point(s,e),cell=Math.floor(p.y)*10+Math.floor(p.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&(s.enemies.length>=3||TD.isBoss(e.type)))TD.heroSkill(s,cell);}}
   assert.ok(n<40000);assert.ok(s.gold>=0);if(w<s.totalWaves)assert.equal(s.phase,'build');
  }
  assert.equal(s.phase,'won');assert.equal(s.wave,30);assert.equal(s.lives,s.maxLives);assert.equal(TD.stars(s),3);assert.ok(s.kills>1000);
 }
});

test('Target conditions reflect live armor and bonus without modifying combat',()=>{
 const s=TD.create(0,{hero:'akira'});TD.place(s,'cinderblade',11);TD.startWave(s);s.spawnQueue=[];
 const e={id:70,type:'rime',progress:1.5,hp:240,maxHp:500,shield:30,freeze:2,dragonFrost:2};s.enemies=[e];const t=TD.towerAt(s,11),before=JSON.stringify(s);
 assert.deepEqual(TD.guardianTargetPreview(s,t,true),{count:1,type:'rime',hp:240,shield:30,conditions:['Frozen','Rime armor','Breath armor']});assert.equal(JSON.stringify(s),before);
 e.burn=2;assert.deepEqual(TD.guardianTargetPreview(s,t,true).conditions,['Burning','Frozen','Cinder bonus +45%']);
});

test('Relic preview uses actual stats and is read-only until chosen',()=>{
 const s=TD.create(0,{hero:'ren',talents:{power:2,wealth:2,sanctuary:1}});buy(s,'spirit');buy(s,'blade');
 for(let w=1;w<=3;w++){TD.startWave(s);finishWave(s);assert.equal(s.phase,'build');}
 const t=s.towers[0],before=JSON.stringify(s);assert.ok(s.relicChoices.includes('fury'));
 const v=TD.relicPreview(s,'fury',t.cell);assert.equal(v.before.damage,TD.stats(t,s).damage);assert.equal(JSON.stringify(s),before);
 assert.ok(TD.chooseRelic(s,'fury'));assert.equal(v.after.damage,TD.stats(t,s).damage);assert.equal(TD.relicPreview(s,'fury',t.cell),null);
});

test('Glass Mender repairs nearby ordinary existing shields only, with freezing and real Seal Monk counter',()=>{
 const s=TD.create(0,{hero:'akira'});TD.place(s,'exorcist',11);TD.startWave(s);s.spawnQueue=[];s.hero.cooldown=99;
 const e={id:701,type:'glassmender',progress:1.5,hp:500,maxHp:500,glassCooldown:.01};
 const near={id:702,type:'shield',progress:1.2,hp:500,maxHp:500,shield:0,maxShield:100};
 const far={id:703,type:'shield',progress:7,hp:500,maxHp:500,shield:0,maxShield:100};
 const boss={id:704,type:'boss',progress:1.1,hp:500,maxHp:500,shield:0,maxShield:100};
 const bare={id:705,type:'scout',progress:1.0,hp:500,maxHp:500,shield:0,maxShield:0};
 s.enemies=[e,near,far,boss,bare];const t=TD.towerAt(s,11);t.cooldown=99;TD.step(s,.05);
 assert.equal(near.shield,20);assert.equal(far.shield,0);assert.equal(boss.shield,0);assert.equal(bare.shield,0);assert.ok(TD.glassPulsing(e));
 e.glassCooldown=.01;e.freeze=1;TD.step(s,.05);assert.equal(near.shield,20);
 e.freeze=0;t.cooldown=0;TD.step(s,.05);assert.ok(TD.sealMuted(e));assert.equal(near.shield,20);
 e.sealMuted=0;near.shield=95;t.cooldown=99;e.glassCooldown=.01;TD.step(s,.05);assert.equal(near.shield,100);
 assert.ok(TD.waveQueue(58,0,'survival').includes('glassmender'));assert.ok(!TD.waveQueue(54,0,'survival').includes('glassmender'));
});

test('Obsidian Needle blocks only ordinary shield repair, with real hits and expiration',()=>{
 const s=TD.create(0,{hero:'akira'});TD.place(s,'obsidian',11);TD.startWave(s);s.spawnQueue=[];s.hero.cooldown=99;
 const a={id:701,type:'scarab',progress:1.5,hp:500,maxHp:500,shield:30,maxShield:100};
 const m={id:702,type:'glassmender',progress:1.2,hp:500,maxHp:500,glassCooldown:.01};s.enemies=[a,m];
 const t=TD.towerAt(s,11);TD.step(s,.05);assert.ok(TD.repairBlocked(a));assert.equal(a.shield,11);
 assert.equal(TD.shellRecharging({...a,shellDelay:0}),false);
 a.repairBlock=0;a.shellDelay=99;m.glassCooldown=.01;t.cooldown=99;TD.step(s,.05);assert.equal(a.shield,31);
 a.type='boss';a.repairBlock=0;t.cooldown=0;TD.step(s,.05);assert.equal(TD.repairBlocked(a),false);
});

test('Repairable priority distributes marks among eligible foes and survives checkpoints',()=>{
 const s=TD.create(0,{hero:'akira'});TD.place(s,'obsidian',11);TD.place(s,'blade',12);
 assert.ok(TD.setTarget(s,11,'repairable'));assert.equal(TD.setTarget(s,12,'repairable'),false);
 assert.equal(TD.towerAt(TD.restore(TD.checkpoint(s)),11).target,'repairable');
 TD.startWave(s);s.spawnQueue=[];s.hero.cooldown=99;TD.towerAt(s,12).cooldown=99;
 const a={id:70,type:'scout',progress:1.8,hp:500,maxHp:500},b={id:71,type:'shield',progress:1.6,hp:500,maxHp:500,shield:0,maxShield:100},c={id:72,type:'scarab',progress:1.4,hp:500,maxHp:500,shield:0,maxShield:100};
 s.enemies=[a,b,c];const t=TD.towerAt(s,11);assert.equal(TD.guardianTargetPreview(s,t).type,'shield');TD.step(s,.05);assert.ok(TD.repairBlocked(b));
 assert.equal(TD.guardianTargetPreview(s,t).type,'scarab');t.cooldown=0;TD.step(s,.05);assert.ok(TD.repairBlocked(c));assert.equal(a.hp,500);
 s.enemies=[a];assert.equal(TD.guardianTargetPreview(s,t).type,'scout');t.cooldown=0;TD.step(s,.05);assert.equal(a.hp,481);
});

test('Glassworks fixed drill wins and prevents ten real repairs on distinct shield-bearing foes',()=>{
 const s=TD.create(16,{mode:'practice',scenario:'glassworks',fixedKit:true});TD.moveHero(s,31);
 for(const [type,cell] of [['obsidian',32],['obsidian',42],['obsidian',52],['obsidian',33],['frost',43],['blade',53],['obsidian',35],['spirit',57],['phoenix',56],['prism',77],['spirit',36]])assert.equal(TD.place(s,type,cell),'');
 for(let w=1;w<=3;w++){
  if(w>1)for(const t of [...s.towers].reverse())if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  for(const t of s.towers)if(t.type==='obsidian')TD.setTarget(s,t.cell,'repairable');
  assert.ok(TD.startWave(s));for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);const e=s.enemies.find(e=>TD.isBoss(e.type))||s.enemies[0];if(e){const q=TD.point(s,e),cell=Math.floor(q.y)*10+Math.floor(q.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&TD.isBoss(e.type))TD.heroSkill(s,cell);}}
  assert.equal(s.phase,w===3?'won':'build');
 }
 assert.equal(s.lives,15);assert.equal(s.practiceStats.glassRepairsBlocked,10);assert.ok(TD.practiceObjective(s).complete);assert.equal(TD.checkpoint(s),null);
});

test('Glass Harbinger links ordinary shield-bearing escorts; real shield break interrupts and fallback transfers actual shield',()=>{
 const s=TD.create(0,{hero:'akira'});TD.place(s,'rift',11);TD.startWave(s);s.spawnQueue=[];s.hero.cooldown=99;
 const e={id:700,type:'glassharbinger',progress:1.2,hp:650,maxHp:1000,shield:0,maxShield:0};
 const a={id:701,type:'shield',progress:1.5,hp:500,maxHp:500,shield:10,maxShield:100};
 const b={id:702,type:'boss',progress:1.1,hp:500,maxHp:500,shield:100,maxShield:100};
 s.enemies=[e,a,b];const t=TD.towerAt(s,11);t.cooldown=99;TD.step(s,.05);assert.equal(e.glassCharge,3.2);assert.deepEqual(e.glassLinks,[701]);assert.ok(TD.glassLinked(a,s));
 t.cooldown=0;TD.step(s,.05);assert.equal(a.shield,0);assert.equal(e.glassBroken,true);assert.equal(e.shield,0);
 e.hp=300;e.glassRecover=0;a.shield=100;a.progress=1.5;t.cooldown=99;TD.step(s,.05);e.glassCharge=.01;TD.step(s,.05);assert.equal(e.shield,50);assert.equal(a.shield,50);assert.equal(b.shield,100);assert.equal(e.glassBroken,false);
 assert.ok(TD.waveQueue(66,0,'survival').includes('glassharbinger'));assert.ok(TD.waveQueue(46,0,'survival').includes('empress'));
});

test('Prismforge Bastion route and terrain valid, Glass Mender and Harbinger campaign roster',()=>{
 const s=TD.create(17,{hero:'ren'});assert.equal(s.totalWaves,32);assert.equal(s.gold,900);assert.equal(s.pathSet.size,s.path.length);
 for(const cell of TD.MAPS[17].pathTerrain.cells)assert.ok(s.pathSet.has(cell),cell);
 for(const cell of TD.MAPS[17].buildTerrain.cells)assert.ok(!s.pathSet.has(cell),cell);
 assert.ok(TD.waveQueue(22,17).includes('glassmender'));assert.deepEqual(TD.campaignBosses(17),[{wave:16,type:'rimedragon'},{wave:24,type:'monarch'},{wave:32,type:'glassharbinger'}]);
 assert.equal(TD.place(s,'obsidian',24),'');assert.equal(TD.restore(TD.checkpoint(s)).map,17);
});

test('Prismforge Court full combat interrupts a genuinely linked ritual and finishes intact',()=>{
 const s=TD.createPrismforgeTrial();assert.equal(s.gold,2190);
 for(const [type,cell] of [['spirit',31],['frost',41],['sun',30],['obsidian',44],['spirit',56],['prism',43],['nova',54],['spirit',25]])assert.equal(TD.place(s,type,cell),'');
 for(let w=1;w<=3;w++){
  if(w>1)for(const t of [...s.towers].reverse())if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  for(const t of s.towers)if(t.type==='obsidian')TD.setTarget(s,t.cell,'repairable');
  assert.ok(TD.startWave(s));for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);const boss=s.enemies.find(e=>TD.isBoss(e.type)),e=boss||s.enemies[0];
   if(w===3&&boss){if((!boss.glassCharge&&boss.glassStage<2)||boss.glassStage==null){for(const t of s.towers)if(['spirit','nova'].includes(t.type))TD.setTarget(s,t.cell,'boss');}
    if(boss.glassCharge>0)for(const t of s.towers)if(t.type!=='obsidian')TD.setTarget(s,t.cell,'shielded');}
   if(e){const q=TD.point(s,e),cell=Math.floor(q.y)*10+Math.floor(q.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&(boss?.glassCharge>0||s.enemies.length>=2))TD.heroSkill(s,cell);}
  }
  assert.equal(s.phase,w===3?'won':'build');
 }
 assert.equal(s.lives,15);assert.equal(s.practiceStats.glassHarbingers,1);assert.equal(s.practiceStats.glassRituals,1);assert.ok(TD.practiceObjective(s).complete);assert.equal(TD.checkpoint(s),null);
});
test('Prismforge full 32-wave Story Yuki and Elite Ren reference defenses finish intact',()=>{
 for(const [difficulty,hero] of [['normal','yuki'],['hard','ren']]){
  const s=TD.create(17,{difficulty,hero,talents:{power:1,wealth:1,sanctuary:1}});TD.moveHero(s,32);
  const buy=type=>{const cells=Array.from({length:80},(_,i)=>i).filter(i=>!s.pathSet.has(i)&&!TD.towerAt(s,i)).sort((a,b)=>TD.deploymentPlan(s,type,b).covered.length-TD.deploymentPlan(s,type,a).covered.length);return TD.place(s,type,cells[0]);};
  for(const [type,cell] of [['obsidian',12],['prism',11],['spirit',31],['frost',41],['rift',24],['sun',30]])assert.equal(TD.place(s,type,cell),'');
  for(let w=1;w<=s.totalWaves;w++){
   if(s.relicChoices.length)TD.chooseRelic(s,s.lives<s.maxLives&&s.relicChoices.includes('ward')?'ward':s.relicChoices.includes('fury')?'fury':s.relicChoices[0]);
   if(w>1){for(const type of ['obsidian','rift','thunder','flame','exorcist','harp','nova','tide'])if(!s.towers.some(t=>t.type===type)&&s.gold>=TD.TOWERS[type].cost)assert.equal(buy(type),'');
    if(w<=12)while(s.gold>=145&&s.towers.length<14)if(buy(s.towers.length%3===0?'frost':'spirit'))break;
    for(const t of s.towers)if(t.level<5&&s.gold>=TD.upgradeCost(t)){if(t.level===3&&!t.spec)TD.specialize(s,t.cell,['nova','thunder'].includes(t.type)?'spread':'focus');TD.upgrade(s,t.cell);}
    while(s.gold>=125&&s.towers.length<25)if(buy('spirit'))break;
   }
   for(const t of s.towers)if(t.type==='obsidian')TD.setTarget(s,t.cell,'repairable');
   assert.ok(TD.startWave(s));let n=0;while(s.phase==='wave'&&n++<40000){TD.step(s,.05);const e=s.enemies.find(e=>TD.isBoss(e.type))||s.enemies.find(e=>e.type==='glassmender')||s.enemies[0];if(e){const p=TD.point(s,e),cell=Math.floor(p.y)*10+Math.floor(p.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&(s.enemies.length>=3||TD.isBoss(e.type)))TD.heroSkill(s,cell);}}
   assert.ok(n<40000);assert.ok(s.gold>=0);if(w<s.totalWaves)assert.equal(s.phase,'build');
  }
  assert.equal(s.phase,'won');assert.equal(s.wave,32);assert.equal(s.lives,s.maxLives);assert.equal(TD.stars(s),3);
 }
});

test('Linked priority intercepts genuine Harbinger-linked shields, then boss and First, with checkpoint safety',()=>{
 const s=TD.create(0,{hero:'akira'});s.gold=1000;TD.place(s,'prism',11);TD.place(s,'blade',12);
 assert.ok(TD.setTarget(s,11,'linked'));assert.equal(TD.setTarget(s,12,'linked'),false);
 assert.equal(TD.towerAt(TD.restore(TD.checkpoint(s)),11).target,'linked');
 TD.startWave(s);s.spawnQueue=[];s.hero.cooldown=99;TD.towerAt(s,12).cooldown=99;
 const a={id:80,type:'scout',progress:1.8,hp:500,maxHp:500,shield:100,maxShield:100};
 const b={id:81,type:'shield',progress:1.5,hp:500,maxHp:500,shield:20,maxShield:100};
 const boss={id:82,type:'glassharbinger',progress:1.2,hp:600,maxHp:1000,shield:0,maxShield:0,glassCharge:3,glassStage:1,glassLinks:[81]};
 s.enemies=[a,b,boss];const t=TD.towerAt(s,11);
 assert.equal(TD.guardianTargetPreview(s,t,true).type,'shield');assert.ok(TD.guardianTargetPreview(s,t,true).conditions.includes('Harbinger link'));
 TD.step(s,.05);assert.equal(b.shield,0);assert.equal(a.shield,100);
 assert.equal(TD.guardianTargetPreview(s,t).type,'glassharbinger');t.cooldown=0;TD.step(s,.05);assert.ok(boss.hp<600);
 s.enemies=[a,b];assert.equal(TD.guardianTargetPreview(s,t).type,'scout');
});

test('Bastion Ram adds two shrine damage only while its shield remains, and spawns in late Survival',()=>{
 assert.ok(!TD.waveQueue(69,0,'survival').includes('ram'));assert.ok(TD.waveQueue(70,0,'survival').includes('ram'));
 for(const [shield,leak] of [[1,4],[0,2]]){
  const s=TD.create(0,{hero:'akira',mode:'survival'});TD.startWave(s);s.spawnQueue=[];s.hero.cooldown=99;const before=s.lives;
  s.enemies=[{id:900,type:'ram',progress:s.path.length-1-.01,hp:500,maxHp:500,shield,maxShield:100}];TD.step(s,.05);
  assert.equal(s.lives,before-leak);assert.equal(s.enemies.length,0);
 }
});

test('Gate Sentinel damage only increases on the last three path segments and suggestions prioritize the exit',()=>{
 const s=TD.create(0,{hero:'akira'});s.gold=1000;const suggestions=TD.placementSuggestions(s,'gate');assert.ok(suggestions[0].gateTiles>=3);
 const p=TD.deploymentPlan(s,'gate',suggestions[0].cell);assert.equal(p.gateTiles.length,suggestions[0].gateTiles);
 assert.equal(TD.place(s,'gate',8),'');assert.equal(TD.towerAt(TD.restore(TD.checkpoint(s)),8).type,'gate');
 TD.startWave(s);s.spawnQueue=[];s.hero.cooldown=99;const t=TD.towerAt(s,8);
 const e={id:910,type:'scout',progress:12.8,hp:500,maxHp:500};s.enemies=[e];
 assert.equal(TD.guardianTargetPreview(s,t,true).conditions.includes('Gate bonus +75%'),false);TD.step(s,.05);assert.equal(e.hp,476);
 e.progress=14.2;t.cooldown=0;assert.ok(TD.guardianTargetPreview(s,t,true).conditions.includes('Gate bonus +75%'));TD.step(s,.05);assert.equal(e.hp,434);
});

test('Last Stand three-wave fixed kit hits six distinct Rams with the gate bonus and keeps the shrine intact',()=>{
 const s=TD.create(0,{mode:'practice',scenario:'lastStand',fixedKit:true,difficulty:'normal'});
 for(const [type,cell] of [['gate',9],['gate',29],['rift',8]])assert.equal(TD.place(s,type,cell),'');
 TD.moveHero(s,19);
 for(let w=1;w<=3;w++){
  if(w>1)for(const t of [...s.towers])if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  assert.ok(TD.startWave(s));for(let i=0;i<50000&&s.phase==='wave';i++)TD.step(s,.05);
  assert.equal(s.phase,w===3?'won':'build');
 }
 assert.equal(s.lives,15);assert.equal(s.practiceStats.gateRams,6);assert.ok(TD.practiceObjective(s).complete);assert.equal(TD.checkpoint(s),null);
});

test('Dawnwatch Keep has a distinct 34-wave route, real Bastion Rams and listed bosses',()=>{
 const s=TD.create(18);assert.equal(s.totalWaves,34);assert.equal(s.gold,970);
 for(const cell of TD.MAPS[18].pathTerrain.cells)assert.ok(s.pathSet.has(cell),cell);
 for(const cell of TD.MAPS[18].buildTerrain.cells)assert.ok(!s.pathSet.has(cell),cell);
 assert.ok(TD.waveQueue(6,18).includes('ram'));assert.ok(TD.waveQueue(34,18).includes('ram'));
 assert.deepEqual(TD.campaignBosses(18),[{wave:17,type:'sovereign'},{wave:26,type:'rimedragon'},{wave:34,type:'glassharbinger'}]);
 assert.equal(TD.place(s,'gate',28),'');assert.equal(TD.restore(TD.checkpoint(s)).map,18);
});

test('Dawnwatch completes all 34 waves Story Yuki and Elite Ren with intact shrine',()=>{
 for(const [difficulty,hero] of [['normal','yuki'],['hard','ren']]){
  const s=TD.create(18,{difficulty,hero,talents:{power:1,wealth:1,sanctuary:1}});TD.moveHero(s,35);
  const buy=type=>{const cells=Array.from({length:80},(_,i)=>i).filter(i=>!s.pathSet.has(i)&&!TD.towerAt(s,i)).sort((a,b)=>TD.deploymentPlan(s,type,b).covered.length-TD.deploymentPlan(s,type,a).covered.length);return TD.place(s,type,cells[0]);};
  for(const type of ['obsidian','prism','spirit','frost','rift','sun','gate']){
   if(type==='gate'){const best=TD.placementSuggestions(s,type)[0];assert.equal(TD.place(s,type,best.cell),'');}
   else assert.equal(buy(type),'');
  }
  for(let w=1;w<=s.totalWaves;w++){
   if(s.relicChoices.length)TD.chooseRelic(s,s.lives<s.maxLives&&s.relicChoices.includes('ward')?'ward':s.relicChoices.includes('fury')?'fury':s.relicChoices[0]);
   if(w>1){
    for(const type of ['obsidian','rift','thunder','flame','exorcist','harp','nova','tide'])if(!s.towers.some(t=>t.type===type)&&s.gold>=TD.TOWERS[type].cost)assert.equal(buy(type),'');
    if(w<=12)while(s.gold>=145&&s.towers.length<14)if(buy(s.towers.length%3===0?'frost':'spirit'))break;
    for(const t of s.towers)if(t.level<5&&s.gold>=TD.upgradeCost(t)){if(t.level===3&&!t.spec)TD.specialize(s,t.cell,['nova','thunder'].includes(t.type)?'spread':'focus');TD.upgrade(s,t.cell);}
   }
   for(const t of s.towers)if(t.type==='obsidian')TD.setTarget(s,t.cell,'repairable');else if(['prism','rift'].includes(t.type))TD.setTarget(s,t.cell,'linked');
   assert.ok(TD.startWave(s));let n=0;while(s.phase==='wave'&&n++<40000){TD.step(s,.05);const e=s.enemies.find(e=>TD.isBoss(e.type))||s.enemies.find(e=>e.type==='glassmender')||s.enemies[0];if(e){const p=TD.point(s,e),cell=Math.floor(p.y)*10+Math.floor(p.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&(TD.isBoss(e.type)||s.enemies.length>=3))TD.heroSkill(s,cell);}}
   assert.equal(s.phase,w===34?'won':'build');
  }
  assert.equal(s.lives,s.maxLives);assert.equal(TD.stars(s),3);
 }
});

test('Solar Colossus requires burn plus slow, otherwise grants non-stacking ordinary escort haste that Tide Keeper clears',()=>{
 assert.ok(TD.waveQueue(77,0,'survival').includes('solar'));assert.ok(!TD.waveQueue(67,0,'survival').includes('solar'));
 const s=TD.create(0,{hero:'akira',mode:'survival'});TD.startWave(s);s.spawnQueue=[];s.hero.cooldown=99;
 const e={id:930,type:'solar',hp:650,maxHp:1000,progress:1.5},a={id:931,type:'scout',hp:1000,maxHp:1000,progress:1.4,courierHaste:4},other={id:932,type:'boss',hp:1000,maxHp:1000,progress:1.3};s.enemies=[e,a,other];
 TD.step(s,.05);assert.ok(e.solarCharge>0);
 e.burn=2;e.burnDps=1;TD.step(s,.05);assert.ok(e.solarCharge>0);
 e.slow=2;TD.step(s,.05);assert.equal(e.solarCharge,0);assert.equal(e.solarBroken,true);
 e.hp=300;e.solarRecover=0;e.slow=0;e.burn=0;
 TD.step(s,.05);e.solarCharge=.01;const pos=a.progress;TD.step(s,.05);
 assert.ok(a.solarHaste>0);assert.ok(!other.solarHaste);assert.equal(e.solarBroken,false);
 assert.ok(Math.abs(a.progress-pos-TD.ENEMIES.scout.speed*TD.modifier(s.wave,s.totalWaves).speed*1.45*.05)<1e-8);
 s.gold=1000;assert.equal(TD.place(s,'tide',11),'');TD.towerAt(s,11).cooldown=0;s.enemies=[a];a.progress=1.4;TD.step(s,.05);assert.equal(a.solarHaste,0);assert.equal(a.courierHaste,0);
});

test('Solar Court full fixed-kit combat stops both surges with real tower and hero statuses',()=>{
 const s=TD.createSolarTrial();assert.equal(s.gold,2235);assert.equal(s.towers.length,3);
 const buy=type=>{const cells=Array.from({length:80},(_,i)=>i).filter(i=>!s.pathSet.has(i)&&!TD.towerAt(s,i)).sort((a,b)=>TD.deploymentPlan(s,type,b).covered.length-TD.deploymentPlan(s,type,a).covered.length);return TD.place(s,type,cells[0]);};
 for(const t of ['flame','frost','spirit','gate','spirit','prism','phoenix','tide'])assert.equal(buy(t),'');
 for(let w=1;w<=3;w++){
  if(w>1)for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  for(const t of s.towers)if(['flame','frost','phoenix','tide'].includes(t.type))TD.setTarget(s,t.cell,'boss');
  assert.ok(TD.startWave(s));for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);const e=s.enemies.find(e=>TD.isBoss(e.type))||s.enemies[0];if(e){const p=TD.point(s,e),cell=Math.floor(p.y)*10+Math.floor(p.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&e.solarCharge>0)TD.heroSkill(s,cell);}}
  assert.equal(s.phase,w===3?'won':'build');
 }
 assert.equal(s.lives,15);assert.equal(s.practiceStats.solarSurgesStopped,2);assert.ok(TD.practiceObjective(s).complete);assert.equal(TD.checkpoint(s),null);
});

test('Twilight Archer gains bonus only on enemies with both real status conditions',()=>{
 const s=TD.create(0,{hero:'akira'});s.gold=1000;assert.equal(TD.place(s,'twilight',11),'');
 assert.equal(TD.towerAt(TD.restore(TD.checkpoint(s)),11).type,'twilight');TD.startWave(s);s.spawnQueue=[];s.hero.cooldown=99;const t=TD.towerAt(s,11);
 const e={id:951,type:'scout',progress:1.5,hp:1000,maxHp:1000};s.enemies=[e];
 for(const [burn,slow,freeze,damage] of [[0,0,0,30],[2,0,0,30],[0,2,0,30],[2,2,0,54],[2,0,2,54]]){
  e.progress=1.5;e.burn=burn;e.burnDps=0;e.slow=slow;e.freeze=freeze;t.cooldown=0;const hp=e.hp;
  assert.equal(TD.guardianTargetPreview(s,t,true).conditions.includes('Twilight bonus +80%'),damage===54);TD.step(s,.05);assert.equal(hp-e.hp,damage);
 }
});

test('Dual status priority selects the combined-status enemy, then returns to First, and is restricted to Twilight Archer',()=>{
 const s=TD.create(0,{hero:'akira'});s.gold=1000;assert.equal(TD.place(s,'twilight',11),'');assert.equal(TD.place(s,'blade',12),'');
 assert.ok(TD.setTarget(s,11,'twilight'));assert.equal(TD.setTarget(s,12,'twilight'),false);
 assert.equal(TD.towerAt(TD.restore(TD.checkpoint(s)),11).target,'twilight');TD.startWave(s);s.spawnQueue=[];s.hero.cooldown=99;
 const t=TD.towerAt(s,11);TD.towerAt(s,12).cooldown=99;
 const a={id:96,type:'scout',progress:1.8,hp:500,maxHp:500,burn:2,burnDps:0},b={id:97,type:'shield',progress:1.5,hp:500,maxHp:500,burn:2,burnDps:0,slow:2};s.enemies=[a,b];
 assert.equal(TD.guardianTargetPreview(s,t).type,'shield');TD.step(s,.05);assert.equal(b.hp,446);assert.equal(a.hp,500);
 b.slow=0;t.cooldown=0;assert.equal(TD.guardianTargetPreview(s,t).type,'scout');TD.step(s,.05);assert.equal(a.hp,470);
});

test('Twilight Forge fixed kit uses both status effects and actual distinct hits to finish intact',()=>{
 const s=TD.create(0,{mode:'practice',scenario:'twilightForge',fixedKit:true,difficulty:'normal'});
 for(const [t,c] of [['flame',11],['frost',12],['twilight',13],['twilight',31],['flame',32],['spirit',24],['gate',9],['rift',8],['twilight',41]])assert.equal(TD.place(s,t,c),'');
 TD.moveHero(s,22);
 for(let w=1;w<=3;w++){
  if(w>1)for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  for(const t of s.towers)if(t.type==='twilight')TD.setTarget(s,t.cell,'twilight');
  assert.ok(TD.startWave(s));for(let i=0;i<50000&&s.phase==='wave';i++)TD.step(s,.05);
  assert.equal(s.phase,w===3?'won':'build');
 }
 assert.equal(s.lives,15);assert.ok(s.practiceStats.twilightHits>=6);assert.ok(TD.practiceObjective(s).complete);assert.equal(TD.checkpoint(s),null);
});

test('Phase Stalker only veils once; normal guardian selection skips it but hero and area still deal damage',()=>{
 assert.ok(TD.waveQueue(80,0,'survival').includes('stalker'));assert.ok(!TD.waveQueue(79,0,'survival').includes('stalker'));
 const s=TD.create(0,{hero:'akira'});s.gold=1000;TD.place(s,'blade',11);TD.place(s,'nova',12);TD.moveHero(s,22);TD.startWave(s);s.spawnQueue=[];
 const blade=TD.towerAt(s,11),nova=TD.towerAt(s,12),e={id:991,type:'stalker',hp:100,maxHp:200,progress:1.5},a={id:992,type:'scout',hp:500,maxHp:500,progress:1.6};s.enemies=[e,a];blade.cooldown=nova.cooldown=s.hero.cooldown=99;
 TD.step(s,.05);assert.ok(TD.phaseVeiled(e));assert.equal(TD.guardianTargetPreview(s,blade).type,'scout');const old=e.hp;
 nova.cooldown=0;TD.step(s,.05);assert.ok(e.hp<old);
 a.hp=0;s.hero.cooldown=0;nova.cooldown=99;const hp=e.hp;TD.step(s,.05);assert.ok(e.hp<hp);
 e.phaseVeil=.01;TD.step(s,.05);assert.equal(TD.phaseVeiled(e),false);TD.step(s,.05);assert.equal(TD.phaseVeiled(e),false);assert.ok(e.phaseUsed);
});

test('Moon Beacon passively reveals only in-range Phase Stalkers even on attack cooldown',()=>{
 const s=TD.create(0,{hero:'akira'});s.gold=1000;assert.equal(TD.place(s,'beacon',11),'');assert.equal(TD.towerAt(TD.restore(TD.checkpoint(s)),11).type,'beacon');
 TD.startWave(s);s.spawnQueue=[];s.hero.cooldown=99;const t=TD.towerAt(s,11);t.cooldown=99;
 const near={id:990,type:'stalker',hp:100,maxHp:200,progress:1.5,phaseVeil:1.4,phaseUsed:true},far={id:991,type:'stalker',hp:100,maxHp:200,progress:8,phaseVeil:1.4,phaseUsed:true};s.enemies=[near,far];
 TD.step(s,.05);assert.equal(TD.phaseVeiled(near),false);assert.ok(near.phaseRevealed>0);assert.ok(TD.phaseVeiled(far));assert.equal(near.hp,100);
 assert.equal(TD.guardianTargetPreview(s,t).type,'stalker');TD.step(s,.05);assert.equal(TD.phaseVeiled(near),false);
});

test('Moon Beacon placement suggestions prefer new reveal coverage instead of overlapping existing aura',()=>{
 const s=TD.create(0);s.gold=1000;
 const first=TD.placementSuggestions(s,'beacon')[0],plan=TD.deploymentPlan(s,'beacon',first.cell);
 assert.equal(first.newReveal,plan.revealTiles.length);assert.ok(plan.revealTiles.length>0);assert.equal(plan.revealRadius,1.8);
 assert.equal(TD.place(s,'beacon',first.cell),'');
 const second=TD.placementSuggestions(s,'beacon')[0],next=TD.deploymentPlan(s,'beacon',second.cell);
 assert.ok(second.newReveal>0);assert.equal(second.newReveal,next.newRevealTiles.length);
 const before=s.gold;TD.deploymentPlan(s,'beacon',second.cell);assert.equal(s.gold,before);
});

test('Moonwatch fixed kit reveals all six distinct Stalkers and wins with intact shrine',()=>{
 const s=TD.create(0,{mode:'practice',scenario:'moonwatch',fixedKit:true,difficulty:'normal'});
 for(const [t,c] of [['beacon',11],['blade',12],['beacon',31],['frost',32],['blade',13],['spirit',24],['gate',9],['rift',8]])assert.equal(TD.place(s,t,c),'');
 TD.moveHero(s,22);
 for(let w=1;w<=3;w++){
  if(w>1)for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  assert.ok(TD.startWave(s));for(let i=0;i<50000&&s.phase==='wave';i++)TD.step(s,.05);
  assert.equal(s.phase,w===3?'won':'build');
 }
 assert.equal(s.lives,15);assert.equal(s.practiceStats.stalkersRevealed,6);assert.ok(TD.practiceObjective(s).complete);assert.equal(TD.checkpoint(s),null);
});

test('Lunar Gatekeeper shroud needs both nearby hero and Beacon, otherwise direct guardian targeting is blocked temporarily',()=>{
 assert.ok(TD.waveQueue(84,0,'survival').includes('lunar'));assert.ok(!TD.waveQueue(64,0,'survival').includes('lunar'));
 const s=TD.create(0,{hero:'akira'});s.gold=1000;TD.place(s,'beacon',11);TD.place(s,'blade',12);TD.moveHero(s,79);TD.startWave(s);s.spawnQueue=[];s.hero.cooldown=99;
 const beacon=TD.towerAt(s,11),blade=TD.towerAt(s,12);beacon.cooldown=blade.cooldown=99;
 const e={id:995,type:'lunar',hp:650,maxHp:1000,progress:1.5},a={id:996,type:'scout',hp:500,maxHp:500,progress:1.4};s.enemies=[e,a];
 TD.step(s,.05);assert.ok(e.lunarCharge>0);TD.step(s,.05);assert.ok(e.lunarCharge>0);
 s.hero.moveCd=0;TD.moveHero(s,22);TD.step(s,.05);assert.equal(e.lunarCharge,0);assert.ok(e.lunarBroken);
 e.hp=300;e.lunarRecover=0;s.hero.moveCd=0;TD.moveHero(s,79);TD.step(s,.05);e.lunarCharge=.01;TD.step(s,.05);
 assert.ok(TD.lunarVeiled(e));assert.equal(TD.guardianTargetPreview(s,blade).type,'scout');
 s.hero.moveCd=0;TD.moveHero(s,22);s.hero.cooldown=0;a.hp=0;const old=e.hp;TD.step(s,.05);assert.ok(e.hp<old);assert.ok(TD.lunarVeiled(e));
 e.lunarVeil=.01;TD.step(s,.05);assert.equal(TD.lunarVeiled(e),false);assert.equal(TD.guardianTargetPreview(s,blade).type,'lunar');
});

test('Lunarglass Observatory distinct 36-wave realm has real Stalker and Lunar, Solar and Glass boss waves',()=>{
 const s=TD.create(19);assert.equal(s.totalWaves,36);assert.equal(s.gold,1030);
 for(const cell of TD.MAPS[19].pathTerrain.cells)assert.ok(s.pathSet.has(cell),cell);for(const cell of TD.MAPS[19].buildTerrain.cells)assert.ok(!s.pathSet.has(cell),cell);
 assert.ok(TD.waveQueue(7,19).includes('stalker'));assert.ok(TD.waveQueue(36,19).includes('ram'));
 assert.deepEqual(TD.campaignBosses(19),[{wave:18,type:'solar'},{wave:27,type:'glassharbinger'},{wave:36,type:'lunar'}]);
 assert.equal(TD.place(s,'beacon',23),'');assert.equal(TD.restore(TD.checkpoint(s)).map,19);
});

test('Lunarglass completes 36 waves Story Yuki and Elite Ren with intact shrine',()=>{
 for(const [difficulty,hero] of [['normal','yuki'],['hard','ren']]){
  const s=TD.create(19,{difficulty,hero,talents:{power:1,wealth:1,sanctuary:1}});TD.moveHero(s,21);
  const buy=type=>{const cells=Array.from({length:80},(_,i)=>i).filter(i=>!s.pathSet.has(i)&&!TD.towerAt(s,i)).sort((a,b)=>TD.deploymentPlan(s,type,b).covered.length-TD.deploymentPlan(s,type,a).covered.length);return TD.place(s,type,cells[0]);};
  for(const t of ['spirit','spirit','nova','thunder','frost','flame','blade'])assert.equal(buy(t),'');
  for(let w=1;w<=s.totalWaves;w++){
   if(s.relicChoices.length)TD.chooseRelic(s,s.lives<s.maxLives&&s.relicChoices.includes('ward')?'ward':s.relicChoices.includes('fury')?'fury':s.relicChoices[0]);
   if(w>1){if(w>=3)for(const type of ['beacon','twilight','gate','sun','obsidian','rift','prism','exorcist','harp','tide'])if(!s.towers.some(t=>t.type===type)&&s.gold>=TD.TOWERS[type].cost)assert.equal(buy(type),'');
    if(w<=12)while(s.gold>=125&&s.towers.length<15)if(buy(s.towers.length%3===0?'frost':'spirit'))break;
    for(const t of s.towers)if(t.level<5&&s.gold>=TD.upgradeCost(t)){if(t.level===3&&!t.spec)TD.specialize(s,t.cell,['nova','thunder'].includes(t.type)?'spread':'focus');TD.upgrade(s,t.cell);}
   }
   for(const t of s.towers)if(t.type==='obsidian')TD.setTarget(s,t.cell,'repairable');else if(['prism','rift'].includes(t.type))TD.setTarget(s,t.cell,'linked');else if(t.type==='twilight')TD.setTarget(s,t.cell,'twilight');
   assert.ok(TD.startWave(s));let n=0;while(s.phase==='wave'&&n++<40000){TD.step(s,.05);const e=s.enemies.find(e=>TD.isBoss(e.type))||s.enemies.find(e=>e.type==='glassmender')||s.enemies[0];if(e){const p=TD.point(s,e),cell=Math.floor(p.y)*10+Math.floor(p.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&(TD.isBoss(e.type)||s.enemies.length>=3))TD.heroSkill(s,cell);}}
   assert.equal(s.phase,w===36?'won':'build');
  }
  assert.equal(s.lives,s.maxLives);assert.equal(TD.stars(s),3);
 }
});

test('Lunarglass Court real fixed-kit combat wins intact after interrupting both positional shrouds',()=>{
 const s=TD.createLunarTrial();assert.equal(s.gold,2320);
 for(const [t,c] of [['beacon',30],['beacon',42],['beacon',62],['flame',33],['spirit',43],['gate',37],['spirit',45],['nova',35]])assert.equal(TD.place(s,t,c),'');
 for(let w=1;w<=3;w++){
  if(w>1)for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  for(const t of s.towers)if(['flame','frost','spirit'].includes(t.type))TD.setTarget(s,t.cell,'boss');
  assert.ok(TD.startWave(s));for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);const e=s.enemies.find(e=>TD.isBoss(e.type))||s.enemies[0];if(e){const p=TD.point(s,e),cell=Math.floor(p.y)*10+Math.floor(p.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&e.lunarCharge>0)TD.heroSkill(s,cell);}}
  assert.equal(s.phase,w===3?'won':'build');
 }
 assert.equal(s.lives,15);assert.equal(s.practiceStats.lunarShroudsStopped,2);assert.ok(TD.practiceObjective(s).complete);assert.equal(TD.checkpoint(s),null);
});

test('Hana Lotus Pulse advances only in-range guardian cooldowns after a genuine skill cast',()=>{
 const s=TD.create(0,{hero:'hana'});s.gold=1000;TD.place(s,'blade',11);TD.place(s,'spirit',12);TD.place(s,'frost',77);
 const restored=TD.restore(TD.checkpoint(s));assert.equal(restored.hero.type,'hana');
 TD.startWave(s);s.spawnQueue=[];const near=TD.towerAt(s,11),mid=TD.towerAt(s,12),far=TD.towerAt(s,77);near.cooldown=2;mid.cooldown=1;far.cooldown=2;mid.timeLock=3;
 assert.notEqual(TD.heroSkill(s,22),'');assert.equal(near.cooldown,2);assert.equal(s.hero.skillCd,0);
 const e={id:1200,type:'scout',hp:500,maxHp:500,progress:1.5};s.enemies=[e];assert.equal(TD.heroSkill(s,22),'');
 assert.equal(e.hp,410);assert.equal(near.cooldown,1);assert.equal(mid.cooldown,.5);assert.equal(far.cooldown,2);assert.equal(mid.timeLock,3);assert.equal(s.hero.skillCd,24);
});

test('Lotus Relay fixed kit Hana advances four distinct real guardian cooldowns, wins intact, no campaign checkpoint',()=>{
 const s=TD.create(0,{mode:'practice',scenario:'lotusRelay',fixedKit:true,difficulty:'normal'});
 for(const [t,c] of [['blade',11],['frost',12],['spirit',13],['prism',31],['flame',32],['nova',24],['gate',9],['rift',8],['twilight',41]])assert.equal(TD.place(s,t,c),'');
 TD.moveHero(s,22);
 for(let w=1;w<=3;w++){
  if(w>1)for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  assert.ok(TD.startWave(s));
  for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);if(s.hero.skillCd<=0){let best=-1,max=1;for(let c=0;c<80;c++){const o=TD.xy(c);if(!s.enemies.some(e=>e.hp>0&&Math.hypot(TD.point(s,e).x-o.x,TD.point(s,e).y-o.y)<=2.1))continue;const n=s.towers.filter(t=>!t.hanaCounted&&t.cooldown>0&&Math.hypot(TD.xy(t.cell).x-o.x,TD.xy(t.cell).y-o.y)<=2.1).length;if(n>max){max=n;best=c;}}if(best>=0)TD.heroSkill(s,best);}}
  assert.equal(s.phase,w===3?'won':'build');
 }
 assert.equal(s.lives,15);assert.equal(s.practiceStats.hanaAccelerated,4);assert.ok(TD.practiceObjective(s).complete);assert.equal(TD.checkpoint(s),null);
});

test('Hana support preview counts actual eligible cooling guardians only where enemies can be targeted',()=>{
 const s=TD.create(0,{hero:'hana'});s.gold=1000;TD.place(s,'blade',11);TD.place(s,'frost',12);TD.place(s,'spirit',77);
 assert.equal(TD.hanaSupportArea(s),null);TD.startWave(s);s.spawnQueue=[];s.towers[0].cooldown=2;s.towers[1].cooldown=1;s.towers[2].cooldown=2;
 const e={id:1500,type:'scout',hp:500,maxHp:500,progress:1.5};s.enemies=[e];
 const preview=TD.hanaSupportArea(s);assert.equal(preview[22],2);assert.equal(preview[77],0);
 assert.equal(s.towers[0].cooldown,2);assert.equal(TD.heroSkill(s,22),'');assert.equal(s.towers[0].cooldown,1);assert.equal(s.towers[1].cooldown,.5);assert.equal(TD.hanaSupportArea(s),null);
});

test('Dawn Purifier cleanses only burning and slow of nearby ordinary allies, with freeze and Seal Monk counters',()=>{
 assert.ok(TD.waveQueue(90,0,'survival').includes('purifier'));assert.ok(!TD.waveQueue(86,0,'survival').includes('purifier'));
 const s=TD.create(0,{hero:'akira'});s.gold=1000;TD.place(s,'exorcist',11);TD.startWave(s);s.spawnQueue=[];s.hero.cooldown=99;const t=TD.towerAt(s,11);t.cooldown=99;
 const p={id:1201,type:'purifier',hp:500,maxHp:500,progress:1.4,purifierCooldown:.01};
 const a={id:1202,type:'shield',hp:500,maxHp:500,progress:1.6,burn:3,burnDps:0,slow:3,freeze:2,stormMark:4,shield:50,maxShield:50};
 const boss={id:1203,type:'boss',hp:500,maxHp:500,progress:1.7,burn:3,burnDps:0,slow:3};const far={id:1204,type:'scout',hp:500,maxHp:500,progress:8,burn:3,burnDps:0,slow:3};s.enemies=[p,a,boss,far];
 TD.step(s,.05);assert.equal(a.burn,0);assert.equal(a.slow,0);assert.ok(a.freeze>0&&a.stormMark>0&&a.shield===50);assert.ok(boss.burn>0&&far.burn>0);assert.ok(TD.purifierPulsing(p));
 a.burn=3;a.slow=3;p.purifierCooldown=.01;p.freeze=1;TD.step(s,.05);assert.ok(a.burn>0&&a.slow>0);
 p.freeze=0;p.purifierCooldown=.01;s.enemies=[p,a];p.progress=1.7;a.progress=1.4;t.cooldown=0;TD.step(s,.05);assert.ok(TD.sealMuted(p));assert.ok(a.burn>0&&a.slow>0);
});

test('Formation blueprint validates types, map, cells and target modes without altering formation',()=>{
 const s=TD.create(0,{hero:'akira'});TD.place(s,'blade',11);TD.place(s,'frost',12);TD.setTarget(s,11,'boss');TD.upgrade(s,11);
 const old=TD.checkpoint(s),p=TD.formationBlueprint(s);assert.equal(p.cost,175);assert.deepEqual(p.units,[{type:'blade',cell:11,target:'boss'},{type:'frost',cell:12,target:'first'}]);assert.deepEqual(TD.checkpoint(s),old);
 for(const invalid of [{...p,map:99},{...p,units:[...p.units,p.units[0]]},{...p,units:[{type:'blade',cell:20,target:'first'}]},{...p,units:[{type:'blade',cell:11,target:'twilight'}]}])assert.equal(TD.validateFormationBlueprint(invalid),null);
});

test('Formation blueprint deploys atomically only in an empty matching campaign before wave 1 with sufficient gold',()=>{
 const from=TD.create(0);TD.place(from,'blade',11);TD.place(from,'frost',12);TD.setTarget(from,11,'boss');const p=TD.formationBlueprint(from);
 for(const s of [TD.create(1),TD.create(0,{mode:'practice',scenario:'mixed'})]){const before=JSON.stringify(s.towers);assert.notEqual(TD.applyFormationBlueprint(s,p),'');assert.equal(JSON.stringify(s.towers),before);}
 const poor=TD.create(0);poor.gold=174;assert.notEqual(TD.applyFormationBlueprint(poor,p),'');assert.equal(poor.gold,174);assert.equal(poor.towers.length,0);
 const s=TD.create(0);assert.equal(TD.applyFormationBlueprint(s,p),'');assert.equal(s.gold,70);assert.equal(s.towers.length,2);assert.equal(s.towers[0].target,'boss');assert.equal(s.towers[0].level,1);
 assert.notEqual(TD.applyFormationBlueprint(s,p),'');assert.equal(s.gold,70);assert.equal(s.towers.length,2);
});

test('Support priority selects true in-range support foes and falls back to First; checkpoint retains mode',()=>{
 const build=TD.create(0);TD.place(build,'blade',11);assert.equal(TD.setTarget(build,11,'support'),true);
 const s=TD.restore(TD.checkpoint(build));assert.equal(TD.towerAt(s,11).target,'support');
 assert.equal(TD.supportEnemy('purifier'),true);assert.equal(TD.supportEnemy('boss'),false);assert.equal(TD.supportEnemy('armor'),false);
 TD.startWave(s);s.spawnQueue=['scout'];s.spawnTimer=99;
 const e=(id,type,progress)=>({id,type,progress,hp:900,maxHp:900,shield:0,maxShield:0,healCd:50,freeze:50,burn:0});
 const lead=e(1,'scout',2),purifier=e(2,'purifier',.3),far=e(3,'warden',6);s.enemies=[lead,purifier,far];
 const t=TD.towerAt(s,11);assert.equal(TD.guardianTargetPreview(s,t).type,'purifier');TD.step(s,.025);
 assert.ok(purifier.hp<900);assert.equal(lead.hp,900);assert.equal(far.hp,900);
 purifier.hp=0;t.cooldown=0;assert.equal(TD.guardianTargetPreview(s,t).type,'scout');TD.step(s,.025);assert.ok(lead.hp<900);
});

test('Verdant Hunter starts on Support priority, deals exactly 80% extra to support, normal damage to scout and boss',()=>{
 const build=TD.create(0);assert.equal(TD.place(build,'hunter',11),'');assert.equal(build.gold,100);const t=TD.towerAt(build,11);assert.equal(t.target,'support');
 const restored=TD.restore(TD.checkpoint(build));assert.equal(TD.towerAt(restored,11).type,'hunter');assert.equal(TD.towerAt(restored,11).target,'support');
 const shot=type=>{
  const s=TD.restore(TD.checkpoint(build));TD.startWave(s);s.spawnQueue=['scout'];s.spawnTimer=99;
  const e={id:1,type,hp:900,maxHp:900,armor:0,shield:0,progress:.3,freeze:50,healCd:50};s.enemies=[e];
  const preview=TD.guardianTargetPreview(s,TD.towerAt(s,11),true);TD.step(s,.025);return {damage:900-e.hp,conditions:preview.conditions};
 };
 const support=shot('purifier'),scout=shot('scout'),boss=shot('boss');
 assert.ok(Math.abs(support.damage-24*1.8)<1e-8);assert.equal(scout.damage,24);assert.ok(Math.abs(boss.damage-24*(1-TD.ENEMIES.boss.armor))<1e-8);
 assert.ok(support.conditions.includes('Hunter bonus +80%'));assert.ok(!boss.conditions.includes('Hunter bonus +80%'));
});

test('Briar Herald death gifts only three eligible nearby allies and is suppressed by freeze or silence',()=>{
 assert.ok(!TD.waveQueue(96,0,'survival').includes('briar'));assert.ok(TD.waveQueue(100,0,'survival').includes('briar'));assert.ok(TD.supportEnemy('briar'));
 const run=mode=>{
  const s=TD.create(0,{mode:'survival'});TD.startWave(s);s.hero=null;s.spawnQueue=['scout'];s.spawnTimer=99;
  const e=(id,type,p,extra={})=>({id,type,progress:p,hp:900,maxHp:900,shield:0,maxShield:0,freeze:0,...extra});
  const b=e(1,'briar',1.5,{hp:0,[mode]:2}),eligible=[e(2,'scout',1.1),e(3,'swift',1.3),e(4,'scout',1.4),e(5,'scout',1.6)];
  const exempt=[e(6,'shield',1.5,{shield:0,maxShield:55}),e(7,'boss',1.5),e(8,'splinter',1.5),e(9,'briar',1.5),e(10,'scout',6)];
  s.enemies=[...eligible,...exempt,b];TD.step(s,.025);return {s,eligible,exempt};
 };
 const a=run('unused');assert.deepEqual(a.eligible.map(e=>e.shield),[0,40,40,40]);assert.deepEqual(a.exempt.map(e=>e.shield),[0,0,0,0,0]);assert.equal(a.s.kills,1);
 for(const mode of ['freeze','sealMuted'])assert.deepEqual(run(mode).eligible.map(e=>e.shield),[0,0,0,0]);
});

test('Briar Grove reference formation clears all three waves while suppressing six genuine Herald gifts',()=>{
 const s=TD.create(0,{mode:'practice',scenario:'briarGrove',fixedKit:true});assert.equal(s.hero.type,'yuki');assert.equal(s.gold,1750);TD.moveHero(s,22);
 for(const [kind,cell] of [['exorcist',11],['exorcist',12],['hunter',13],['hunter',31],['frost',32],['prism',24],['nova',41],['spirit',9],['gate',8],['sun',42]]){assert.equal(TD.place(s,kind,cell),'');if(kind==='exorcist')TD.setTarget(s,cell,'support');}
 for(let wave=1;wave<=3;wave++){if(wave>1)for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);assert.ok(TD.startWave(s));for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);if(s.hero.skillCd<=0){const e=s.enemies.find(e=>e.type==='briar'&&e.hp>0&&!e.sealMuted);if(e){const p=TD.point(s,e);TD.heroSkill(s,Math.floor(p.y)*TD.COLS+Math.floor(p.x));}}}}
 assert.equal(s.phase,'won');assert.equal(s.lives,15);assert.equal(s.practiceStats.briarStopped,6);assert.equal(TD.practiceObjective(s).complete,true);
});

test('Briar Queen crown summons an owned Herald; only its freeze or silence prevents the capped shield',()=>{
 assert.ok(TD.isBoss('briarqueen'));assert.ok(TD.waveQueue(107,0,'survival').includes('briarqueen'));
 const make=()=>{const s=TD.create(0,{mode:'survival'});TD.startWave(s);s.spawnQueue=['scout'];s.spawnTimer=999;s.hero=null;
  const q={id:900,type:'briarqueen',hp:600,maxHp:1000,shield:0,maxShield:0,progress:1.5,freeze:0};s.enemies=[q];TD.step(s,.025);
  const link=s.enemies.find(e=>e.type==='briar');assert.ok(link&&TD.briarLinked(link,s));assert.equal(q.briarCharge,4.5);return {s,q,link};};
 for(const mode of ['freeze','sealMuted']){const {s,q,link}=make();link[mode]=2;TD.step(s,.025);assert.equal(q.briarCharge,0);assert.equal(q.briarBroken,true);assert.equal(q.shield,0);assert.ok(!TD.briarLinked(link,s));}
 const {s,q,link}=make();link.hp=0;q.briarCharge=.01;TD.step(s,.025);assert.equal(q.briarBroken,false);assert.equal(q.shield,180);assert.equal(q.maxShield,180);
 q.briarRecover=0;q.hp=290;TD.step(s,.025);const next=s.enemies.find(e=>TD.briarLinked(e,s));assert.ok(next&&next.id!==link.id);q.briarCharge=.01;TD.step(s,.025);assert.equal(q.shield,180);
});

test('Briar Crown Garden has a unique 25-cell route, distinct terrain and actual three boss waves',()=>{
 const s=TD.create(20);assert.equal(s.path.length,25);assert.equal(s.pathSet.size,25);
 for(const cell of TD.MAPS[20].buildTerrain.cells)assert.ok(!s.pathSet.has(cell));
 for(const cell of TD.MAPS[20].pathTerrain.cells)assert.ok(s.pathSet.has(cell));
 for(let w=1;w<=38;w++){const q=TD.waveQueue(w,20);assert.ok([...q].every(k=>Object.hasOwn(TD.ENEMIES,k)));}
 assert.ok(TD.waveQueue(6,20).includes('briar'));assert.ok(TD.waveQueue(6,20).includes('purifier'));
 assert.deepEqual(TD.campaignBosses(20),[{wave:19,type:'solar'},{wave:30,type:'lunar'},{wave:38,type:'briarqueen'}]);
});

test('Briar Crown Garden full Story and Elite campaigns win with perfect shrines and real tactical counterplay',()=>{
 for(const difficulty of ['normal','hard']){
  const s=TD.create(20,{hero:'yuki',difficulty});
  const buy=type=>{const best=TD.placementSuggestions(s,type)[0];return best?TD.place(s,type,best.cell):'no tile'};
  for(const type of ['hunter','exorcist','flame','frost','spirit','prism','sun','gate'])assert.equal(buy(type),'');
  for(let w=1;w<=38;w++){
   if(s.relicChoices.length)TD.chooseRelic(s,s.lives<s.maxLives&&s.relicChoices.includes('ward')?'ward':s.relicChoices.includes('fury')?'fury':s.relicChoices[0]);
   if(w>1){
    for(const type of ['obsidian','rift','thunder','phoenix','harp','nova','tide','beacon'])if(!s.towers.some(t=>t.type===type)&&s.gold>=TD.TOWERS[type].cost)assert.equal(buy(type),'');
    const cap=w<=12?16:w<=20?23:32;
    while(s.gold>=165&&s.towers.length<cap)if(buy(['frost','hunter','spirit','gate','flame'][s.towers.length%5]))break;
    for(const t of s.towers)if(t.level<5&&s.gold>=TD.upgradeCost(t)){if(t.level===3&&!t.spec)TD.specialize(s,t.cell,['nova','thunder'].includes(t.type)?'spread':'focus');TD.upgrade(s,t.cell);}
   }
   for(const t of s.towers){if(t.type==='exorcist'||t.type==='hunter')TD.setTarget(s,t.cell,'support');else if(t.type==='obsidian')TD.setTarget(s,t.cell,'repairable');else if(['prism','rift'].includes(t.type))TD.setTarget(s,t.cell,'linked');}
   assert.ok(TD.startWave(s));let i=0;while(s.phase==='wave'&&i++<40000){TD.step(s,.05);const e=s.enemies.find(e=>TD.briarLinked(e,s))||s.enemies.find(e=>TD.isBoss(e.type))||s.enemies[0];if(e){const p=TD.point(s,e),cell=Math.floor(p.y)*10+Math.floor(p.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&(TD.isBoss(e.type)||TD.briarLinked(e,s)||s.enemies.length>=3))TD.heroSkill(s,cell);}}
   assert.equal(s.phase,w===38?'won':'build','wave '+w+' '+difficulty);
  }
  assert.equal(s.lives,s.maxLives);assert.equal(TD.stars(s),3);
 }
});

test('Briar Crown Court full fixed kit defeats Queen and interrupts both crown rituals with perfect shrine',()=>{
 const s=TD.createBriarTrial();assert.equal(s.gold,2445);assert.equal(s.hero.type,'yuki');assert.equal(s.towers.length,3);
 assert.deepEqual(s.towers.map(t=>[t.type,t.cell,t.target]),[['hunter',24,'support'],['exorcist',23,'support'],['frost',46,'first']]);
 for(const type of ['hunter','exorcist','flame','frost','spirit','prism','sun','gate','tide','nova','beacon','harp','rift','phoenix'])assert.equal(TD.place(s,type,TD.placementSuggestions(s,type)[0].cell),'');
 for(let w=1;w<=3;w++){
  if(w>1)for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  for(const t of s.towers)if(t.type==='exorcist'||t.type==='hunter')TD.setTarget(s,t.cell,'support');
  assert.ok(TD.startWave(s));for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);const e=s.enemies.find(e=>TD.briarLinked(e,s))||s.enemies.find(e=>TD.isBoss(e.type))||s.enemies[0];if(e){const p=TD.point(s,e),cell=Math.floor(p.y)*10+Math.floor(p.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&TD.briarLinked(e,s))TD.heroSkill(s,cell);}}
  assert.equal(s.phase,w===3?'won':'build');
 }
 assert.equal(s.lives,15);assert.equal(s.practiceStats.briarQueenDefeated,1);assert.equal(s.practiceStats.briarCrownStopped,2);assert.ok(TD.practiceObjective(s).complete);assert.equal(TD.checkpoint(s),null);
});

test('Crown link targeting prioritizes the actual owner-linked Herald, then support and First, and persists with correct restrictions',()=>{
 const build=TD.create(0);build.gold=999;TD.place(build,'exorcist',11);TD.place(build,'blade',12);
 assert.equal(TD.setTarget(build,11,'crown'),true);assert.equal(TD.setTarget(build,12,'crown'),false);
 const s=TD.restore(TD.checkpoint(build));const t=TD.towerAt(s,11);assert.equal(t.target,'crown');s.towers=[t];TD.startWave(s);s.spawnTimer=99;s.spawnQueue=['scout'];s.hero=null;
 const foe=(id,type,progress)=>({id,type,progress,hp:900,maxHp:900,shield:0,maxShield:0,freeze:0,healCd:99});
 const q={...foe(901,'briarqueen',1.2),briarCharge:3,briarLinkId:902,briarStage:1},link={...foe(902,'briar',.3),briarOwner:901},support=foe(903,'purifier',1.8),lead=foe(904,'scout',2);
 s.enemies=[lead,support,q,link];
 const preview=TD.guardianTargetPreview(s,t,true);assert.equal(preview.type,'briar');assert.ok(preview.conditions.includes('Briar crown link'));
 TD.step(s,.025);assert.ok(link.hp<900);assert.equal(support.hp,900);assert.equal(q.briarBroken,true);
 t.cooldown=0;assert.equal(TD.guardianTargetPreview(s,t).type,'purifier');TD.step(s,.025);assert.ok(support.hp<900);
 s.enemies=[lead,q];t.cooldown=0;assert.equal(TD.guardianTargetPreview(s,t).type,'scout');
});

test('Briar Warder prevents Binding for nearby other guardians, does not stack, and cannot remove time lock',()=>{
 const s=TD.create(0);s.gold=1000;TD.place(s,'blade',11);TD.place(s,'warder',12);TD.place(s,'blade',8);TD.place(s,'warder',13);
 const t=TD.towerAt(s,11),w=TD.towerAt(s,12),w2=TD.towerAt(s,13),far=TD.towerAt(s,8);
 const make=(id,progress)=>({id,type:'binder',progress,hp:900,maxHp:900});
 s.enemies=[make(1,1),make(2,13)];
 assert.equal(TD.warderSource(s,t),w);assert.equal(TD.binderSource(s,t),null);assert.equal(TD.stats(t,s).interval,TD.TOWERS.blade.interval);
 assert.equal(TD.warderSource(s,w),w2);w2.timeLock=2;assert.equal(TD.warderSource(s,w),null);assert.ok(TD.binderSource(s,w));
 w.timeLock=2;assert.ok(TD.binderSource(s,t));assert.equal(TD.stats(t,s).interval,TD.TOWERS.blade.interval*1.25);
 assert.equal(TD.warderSource(s,far),null);t.timeLock=2;w.timeLock=0;assert.equal(TD.warderSource(s,t),w);assert.equal(t.timeLock,2);
 const restored=TD.restore(TD.checkpoint(s));assert.equal(TD.towerAt(restored,12).type,'warder');
});

test('Briar Warder placement preview counts newly protected and already protected guardians without purchases or save changes',()=>{
 const s=TD.create(0);s.gold=650;for(const [type,cell] of [['blade',10],['spirit',12],['frost',1],['warder',0]])assert.equal(TD.place(s,type,cell),'');
 const before=TD.checkpointJSON(s),p=TD.deploymentPlan(s,'warder',11);
 assert.equal(p.warderRadius,1.8);assert.deepEqual(p.wardAura.map(t=>[t.cell,t.already]),[[10,true],[12,false],[1,true],[0,false]]);
 const hints=TD.placementSuggestions(s,'warder');assert.ok(hints.length);assert.equal(hints[0].newWard,2);
 assert.equal(TD.checkpointJSON(s),before);assert.equal(TD.place(s,'warder',11),'');assert.ok(TD.warderSource(s,TD.towerAt(s,12)));assert.ok(TD.warderSource(s,TD.towerAt(s,0)));
});

test('Thorn Charger appears at Survival 110 and its first shield break triggers only one controllable sprint',()=>{
 const make=()=>{const s=TD.create(0,{mode:'survival'});s.wave=109;TD.startWave(s);while(!s.enemies.some(e=>e.type==='thorncharger')&&s.elapsed<100&&s.phase==='wave'){s.lives=s.maxLives;TD.step(s,.05)}const e=s.enemies.find(e=>e.type==='thorncharger');assert.ok(e);e.progress=1;s.enemies=[e];s.spawnQueue=[];if(s.hero)s.hero.cooldown=99;return {s,e}};
 assert.ok(!TD.waveQueue(109,0,'survival').includes('thorncharger'));
 assert.ok(TD.waveQueue(110,0,'survival').includes('thorncharger'));
 const {s,e}=make();assert.ok(e.shield>0);e.shield=0;TD.step(s,.05);assert.ok(TD.thornSurging(e));assert.ok(e.thornSpent);
 e.slow=1;TD.step(s,.05);assert.equal(e.thornDash,0);e.slow=0;e.shield=30;TD.step(s,.05);e.shield=0;TD.step(s,.05);assert.ok(!TD.thornSurging(e));
 const frozen=make();frozen.e.shield=0;frozen.e.freeze=1;TD.step(frozen.s,.05);assert.ok(frozen.e.thornSpent);assert.ok(!TD.thornSurging(frozen.e));frozen.e.freeze=0;TD.step(frozen.s,.05);assert.ok(!TD.thornSurging(frozen.e));
 const full=make();full.e.shield=0;const before=full.e.progress;TD.step(full.s,.05);const dashMove=full.e.progress-before;full.e.thornDash=0;const plain=full.e.progress;TD.step(full.s,.05);assert.ok(Math.abs(dashMove/(full.e.progress-plain)-1.6)<.001);
});

test('Thorn Netter slows an active rush and prevents first shield-break sprint without bonuses to ordinary foes',()=>{
 const get=(type,attrs)=>{const s=TD.create(0);s.gold=500;assert.equal(TD.place(s,'netter',11),'');TD.startWave(s);s.spawnQueue=[];const e={id:1,type,hp:900,maxHp:900,progress:1,shield:0,maxShield:0,...attrs};s.enemies=[e];const preview=TD.guardianTargetPreview(s,TD.towerAt(s,11),true);TD.step(s,.025);return {s,e,preview}};
 const active=get('thorncharger',{thornSpent:true,thornDash:2});assert.ok(active.preview.conditions.includes('Netter bonus +50%'));assert.equal(active.e.hp,858);assert.equal(active.e.thornDash,0);assert.ok(active.e.slow>1.9);
 const ordinary=get('scout',{});assert.equal(ordinary.e.hp,872);assert.ok(!(ordinary.e.slow>0));
 const shell=get('thorncharger',{shield:20,maxShield:60});assert.equal(shell.e.shield,0);assert.ok(shell.e.thornSpent);assert.ok(!TD.thornSurging(shell.e));assert.ok(shell.e.slow>1.9);
});

test('Thorn Run reference fixed kit clears all three waves with six genuine stopped sprints',()=>{
 const s=TD.create(0,{mode:'practice',scenario:'thornRun',fixedKit:true});
 assert.equal(s.hero.type,'yuki');assert.equal(s.gold,1800);TD.moveHero(s,22);
 for(const [kind,cell] of [['netter',11],['netter',12],['frost',13],['netter',31],['frost',32],['prism',24],['nova',41],['spirit',9],['gate',8],['sun',42]])assert.equal(TD.place(s,kind,cell),'');
 for(let wave=1;wave<=3;wave++){
  if(wave>1)for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  TD.startWave(s);for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);if(s.hero.skillCd<=0){const e=s.enemies.find(e=>e.type==='thorncharger'&&e.hp>0&&!e.thornCounted);if(e){const p=TD.point(s,e);TD.heroSkill(s,Math.floor(p.y)*TD.COLS+Math.floor(p.x));}}}
 }
 assert.equal(s.phase,'won');assert.equal(s.lives,s.maxLives);assert.equal(s.practiceStats.thornStopped,6);assert.ok(TD.practiceObjective(s).complete);
});

test('Abyssal Leviathan true survival spawn at 118, sustained retreat interrupts, failed grasp locks only movement',()=>{
 assert.ok(!TD.waveQueue(117,0,'survival').includes('leviathan'));assert.ok(TD.waveQueue(118,0,'survival').includes('leviathan'));
 const make=()=>{const s=TD.create(0,{mode:'survival',hero:'yuki'});s.wave=117;TD.startWave(s);while(!s.enemies.some(e=>e.type==='leviathan')&&s.elapsed<140&&s.phase==='wave'){s.lives=s.maxLives;TD.step(s,.05)}const e=s.enemies.find(e=>e.type==='leviathan');assert.ok(e);e.progress=1;e.freeze=50;e.hp=e.maxHp*.64;s.enemies=[e];s.spawnQueue=[];s.hero.cell=s.path[1][1]*TD.COLS+s.path[1][0];s.hero.cooldown=99;s.hero.moveCd=0;s.hero.skillCd=8;TD.step(s,.05);assert.ok(e.abyssCharge>0);return {s,e}};
 const a=make();assert.equal(TD.moveHero(a.s,79),'');for(let i=0;i<10;i++)TD.step(a.s,.05);assert.ok(a.e.abyssCharge>0);for(let i=0;i<8;i++)TD.step(a.s,.05);assert.ok(a.e.abyssBroken);assert.equal(a.e.abyssCharge,0);
 const f=make();for(let i=0;i<85;i++)TD.step(f.s,.05);assert.equal(f.e.abyssCharge,0);assert.equal(f.e.abyssBroken,false);assert.ok(f.s.hero.moveCd>3);assert.ok(f.s.hero.skillCd<4);assert.equal(TD.moveHero(f.s,79),'Hero movement cooling down.');
});

test('Abyssal Court fixed kit clears all three waves, evading both actual Tidal Grasps',()=>{
 const s=TD.createAbyssTrial();assert.equal(s.hero.type,'sora');assert.equal(s.gold,2725);assert.equal(s.towers.length,3);
 for(const type of ['netter','spirit','prism','frost','sun','gate','tide','nova','flame','harp','rift','phoenix','glacier','cinderblade','spirit']){const p=TD.placementSuggestions(s,type)[0];if(p&&s.gold>=TD.TOWERS[type].cost)assert.equal(TD.place(s,type,p.cell),'');}
 for(let wave=1;wave<=3;wave++){if(wave>1)for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);TD.startWave(s);
  for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);const e=s.enemies.find(e=>e.type==='leviathan')||s.enemies[0];if(e){const p=TD.point(s,e),cell=Math.floor(p.y)*10+Math.floor(p.x);if(s.hero.moveCd<=0){if(e.type==='leviathan'&&e.abyssCharge>0){const away=Array.from({length:80},(_,i)=>i).sort((a,b)=>Math.hypot(TD.xy(b).x-p.x,TD.xy(b).y-p.y)-Math.hypot(TD.xy(a).x-p.x,TD.xy(a).y-p.y))[0];TD.moveHero(s,away);}else TD.moveHero(s,cell);}if(s.hero.skillCd<=0&&e.type==='leviathan')TD.heroSkill(s,cell);}}
 }
 assert.equal(s.phase,'won');assert.equal(s.lives,s.maxLives);assert.equal(s.practiceStats.abyssGraspsStopped,2);assert.ok(TD.practiceObjective(s).complete);
});

test('Abyssal Harbor has 31 contiguous tiles, legal resonance/recovery terrain and three real boss forecasts',()=>{
 const s=TD.create(21);assert.equal(s.path.length,31);assert.equal(s.pathSet.size,31);
 for(const cell of TD.MAPS[21].buildTerrain.cells)assert.ok(!s.pathSet.has(cell));
 for(const cell of TD.MAPS[21].pathTerrain.cells)assert.ok(s.pathSet.has(cell));
 assert.ok(TD.waveQueue(6,21).includes('thorncharger'));assert.ok(TD.waveQueue(6,21).includes('glassmender'));
 assert.deepEqual(TD.campaignBosses(21),[{wave:20,type:'solar'},{wave:32,type:'briarqueen'},{wave:40,type:'leviathan'}]);
});
test('Abyssal Harbor full Story and Elite campaigns win with three stars using real placements and retreat',()=>{
 for(const difficulty of ['normal','hard']){
  const s=TD.create(21,{hero:'sora',difficulty});
  const buy=type=>{const best=TD.placementSuggestions(s,type)[0];return best?TD.place(s,type,best.cell):'no tile'};
  for(const type of ['netter','exorcist','flame','frost','spirit','prism','sun','gate'])assert.equal(buy(type),'');
  for(let w=1;w<=40;w++){
   if(s.relicChoices.length)TD.chooseRelic(s,s.lives<s.maxLives&&s.relicChoices.includes('ward')?'ward':s.relicChoices.includes('fury')?'fury':s.relicChoices[0]);
   if(w>1){for(const type of ['hunter','obsidian','rift','thunder','phoenix','harp','nova','tide','beacon'])if(!s.towers.some(t=>t.type===type)&&s.gold>=TD.TOWERS[type].cost)assert.equal(buy(type),'');const cap=w<=12?16:w<=20?23:34;while(s.gold>=165&&s.towers.length<cap)if(buy(['frost','hunter','spirit','gate','flame','netter'][s.towers.length%6]))break;for(const t of s.towers)if(t.level<5&&s.gold>=TD.upgradeCost(t)){if(t.level===3&&!t.spec)TD.specialize(s,t.cell,['nova','thunder'].includes(t.type)?'spread':'focus');TD.upgrade(s,t.cell);}}
   for(const t of s.towers){if(t.type==='exorcist'||t.type==='hunter')TD.setTarget(s,t.cell,'support');else if(t.type==='obsidian')TD.setTarget(s,t.cell,'repairable');else if(['prism','rift'].includes(t.type))TD.setTarget(s,t.cell,'linked');}
   assert.ok(TD.startWave(s));let i=0;while(s.phase==='wave'&&i++<40000){TD.step(s,.05);const e=s.enemies.find(e=>TD.briarLinked(e,s))||s.enemies.find(e=>TD.isBoss(e.type))||s.enemies[0];if(e){const p=TD.point(s,e),cell=Math.floor(p.y)*10+Math.floor(p.x);if(s.hero.moveCd<=0){if(e.type==='leviathan'&&e.abyssCharge>0){const away=Array.from({length:80},(_,i)=>i).sort((a,b)=>Math.hypot(TD.xy(b).x-p.x,TD.xy(b).y-p.y)-Math.hypot(TD.xy(a).x-p.x,TD.xy(a).y-p.y))[0];TD.moveHero(s,away);}else TD.moveHero(s,cell);}if(s.hero.skillCd<=0&&(TD.isBoss(e.type)||TD.briarLinked(e,s)||s.enemies.length>=3))TD.heroSkill(s,cell);}}
   assert.equal(s.phase,w===40?'won':'build','wave '+w+' '+difficulty);
  }
  assert.equal(s.lives,s.maxLives);assert.equal(TD.stars(s),3);
 }
});

test('Abyssal retreat preview marks exact current range, recomputes with boss movement and never mutates battle',()=>{
 const s=TD.createAbyssTrial();TD.startWave(s);s.spawnQueue=[];s.enemies=[{id:1,type:'leviathan',hp:100,maxHp:100,progress:2,abyssCharge:4}];
 const before=JSON.stringify(s),safe=TD.abyssSafeTiles(s),p=TD.point(s,s.enemies[0]);assert.equal(safe.length,80);
 for(let i=0;i<80;i++){const q=TD.xy(i);assert.equal(safe[i],Number(Math.hypot(q.x-p.x,q.y-p.y)>2.6));}
 assert.equal(JSON.stringify(s),before);s.enemies[0].progress=5;assert.notDeepEqual([...TD.abyssSafeTiles(s)],[...safe]);
 s.enemies[0].abyssCharge=0;assert.equal(TD.abyssSafeTiles(s),null);
});

test('Undertow Eel real spawn, nonstacking movement recovery reduction and freeze/silence counter',()=>{
 assert.ok(TD.waveQueue(120,0,'survival').includes('undertow'));assert.ok(!TD.waveQueue(119,0,'survival').includes('undertow'));assert.ok(TD.waveQueue(26,21).includes('undertow'));
 const s=TD.create(0,{mode:'survival',hero:'yuki'});s.wave=119;TD.startWave(s);while(!s.enemies.some(e=>e.type==='undertow')&&s.elapsed<100&&s.phase==='wave'){s.lives=s.maxLives;TD.step(s,.05)}
 const e=s.enemies.find(e=>e.type==='undertow');assert.ok(e);e.progress=1;s.enemies=[e];s.spawnQueue=[];s.hero.cell=s.path[1][1]*10+s.path[1][0];s.hero.cooldown=99;s.hero.moveCd=2;s.hero.skillCd=8;
 assert.equal(TD.heroMovementRecovery(s),.65);s.enemies.push({...e,id:999});TD.step(s,.1);assert.ok(Math.abs(s.hero.moveCd-1.935)<1e-5);assert.ok(Math.abs(s.hero.skillCd-7.9)<1e-5);
 e.freeze=1;s.enemies[1].sealMuted=1;assert.equal(TD.heroMovementRecovery(s),1);TD.step(s,.1);assert.ok(Math.abs(s.hero.moveCd-1.835)<1e-5);
 e.freeze=0;s.enemies[1].sealMuted=0;s.hero.cell=79;assert.equal(TD.heroMovementRecovery(s),1);
 assert.ok(TD.supportEnemy('undertow'));
});

test('Tide Lantern protects hero movement recovery in range, nonstacking and disabled by time lock',()=>{
 const s=TD.create(0,{hero:'yuki'});s.gold=1000;
 assert.equal(TD.place(s,'tidelantern',11),'');assert.equal(TD.place(s,'tidelantern',12),'');TD.startWave(s);s.spawnQueue=[];s.hero.cell=21;s.hero.cooldown=99;s.hero.moveCd=3.5;
 const e={id:1,type:'undertow',hp:900,maxHp:900,progress:1,shield:0,maxShield:0};s.enemies=[e];assert.ok(TD.heroUndertowSource(s));assert.ok(TD.heroAnchorSource(s));assert.equal(TD.heroMovementRecovery(s),1);
 s.towers.forEach(t=>t.cooldown=99);TD.step(s,.1);assert.ok(Math.abs(s.hero.moveCd-3.4)<.001);
 s.towers[0].timeLock=2;assert.ok(TD.heroAnchorSource(s));s.towers[1].timeLock=2;assert.equal(TD.heroMovementRecovery(s),.65);
 s.hero.cell=79;assert.equal(TD.heroMovementRecovery(s),1);
});

test('Tide Lantern placement preview ranks new hero protection, identifies overlap and costs nothing',()=>{
 const s=TD.create(0,{hero:'yuki'});s.gold=650;TD.moveHero(s,21);
 const before=JSON.stringify(s),near=TD.deploymentPlan(s,'tidelantern',11),far=TD.deploymentPlan(s,'tidelantern',79);
 assert.ok(near.anchorAura.inRange);assert.equal(near.anchorAura.already,false);assert.equal(near.anchorAura.radius,1.8);assert.equal(far.anchorAura.inRange,false);
 assert.equal(TD.placementSuggestions(s,'tidelantern')[0].newAnchor,1);assert.equal(JSON.stringify(s),before);
 assert.equal(TD.place(s,'tidelantern',11),'');const overlap=TD.deploymentPlan(s,'tidelantern',12);assert.ok(overlap.anchorAura.inRange&&overlap.anchorAura.already);assert.equal(s.gold,505);
});

test('Undertow Relay full fixed kit wins with actual protected recovery and unspent campaign rewards',()=>{
 const s=TD.create(0,{mode:'practice',scenario:'undertowRelay',fixedKit:true});assert.equal(s.hero.type,'sora');assert.equal(s.gold,1850);TD.moveHero(s,21);
 for(const [kind,cell] of [['tidelantern',11],['tidelantern',12],['spirit',34],['frost',44],['gate',8],['sun',42],['tide',35]])assert.equal(TD.place(s,kind,cell),'');
 for(let w=1;w<=3;w++){if(w>1)for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);TD.startWave(s);for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);const e=s.enemies.find(e=>e.type==='undertow'&&e.hp>0&&TD.undertowActive(e));if(e&&s.hero.moveCd<=0){const p=TD.point(s,e);const cells=[21,22,11,12,20,10].filter(c=>TD.heroAnchorSource(s,c)&&Math.hypot(TD.xy(c).x-p.x,TD.xy(c).y-p.y)<=1.5);if(cells.length)TD.moveHero(s,cells[0]);}else if(s.hero.skillCd<=0&&s.enemies.length>=3&&!e){const p=TD.point(s,s.enemies[0]);TD.heroSkill(s,Math.floor(p.y)*10+Math.floor(p.x));}}}
 assert.equal(s.phase,'won');assert.equal(s.lives,s.maxLives);assert.ok(s.practiceStats.undertowProtectedTime>=6);assert.ok(TD.practiceObjective(s).complete);
});

test('Mira Riptide Step hits a real group and restores movement, never on an empty cast or during Tidal Grasp',()=>{
 const s=TD.create(0,{hero:'mira'});TD.startWave(s);s.spawnQueue=[];s.hero.cell=21;s.hero.moveCd=2.5;s.hero.cooldown=99;
 const e={id:1,type:'scout',progress:1,hp:1000,maxHp:1000};s.enemies=[e];
 assert.equal(TD.heroSkill(s,79),'Target a group of enemies.');assert.equal(s.hero.moveCd,2.5);assert.equal(s.hero.skillCd,0);
 assert.equal(TD.heroSkill(s,21),'');assert.equal(e.hp,895);assert.equal(s.hero.moveCd,0);assert.equal(s.hero.skillCd,22);assert.equal(TD.moveHero(s,79),'');
 s.hero.skillCd=0;s.hero.moveCd=3.5;s.hero.graspLock=3.5;assert.equal(TD.heroSkill(s,21),'');assert.equal(s.hero.moveCd,3.5);assert.ok(s.hero.graspLock>0);
 assert.equal(TD.moveHero(s,21),'Hero movement cooling down.');
});

test('Riptide Run fixed Mira, genuine cooldown refreshes and perfect three-wave win',()=>{
 const s=TD.create(0,{mode:'practice',fixedKit:true,scenario:'riptideRun'});assert.equal(s.hero.type,'mira');assert.equal(s.gold,1850);TD.moveHero(s,21);
 for(const [type,cell] of [['weaver',11],['frost',34],['spirit',44],['tide',35]])assert.equal(TD.place(s,type,cell),'');
 for(let w=1;w<=3;w++){
  if(w===3)for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);
  TD.startWave(s);for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);if(s.hero.skillCd<=0&&s.enemies.length){const p=TD.point(s,s.enemies[0]);if(s.hero.moveCd<=0)TD.moveHero(s,s.hero.cell===21?22:21);if(s.hero.moveCd>0)TD.heroSkill(s,Math.floor(p.y)*10+Math.floor(p.x));}}
 }
 assert.equal(s.phase,'won');assert.equal(s.lives,s.maxLives);assert.ok(s.practiceStats.miraRefreshes>=2);assert.equal(TD.practiceObjective(s).complete,true);
});

test('Coral Siren live range debuff does not stack, freeze and silence restore true targeting',()=>{
 assert.ok(TD.waveQueue(130,0,'survival').includes('siren'));assert.ok(!TD.waveQueue(129,0,'survival').includes('siren'));assert.ok(TD.waveQueue(28,21).includes('siren'));assert.ok(TD.supportEnemy('siren'));
 const s=TD.create(0,{hero:null});s.gold=500;TD.place(s,'spirit',11);const t=s.towers[0];const before=TD.stats(t,s);TD.startWave(s);s.spawnQueue=[];s.enemies=[{id:1,type:'siren',hp:500,maxHp:500,progress:1},{id:2,type:'siren',hp:500,maxHp:500,progress:1},{id:3,type:'scout',hp:500,maxHp:500,progress:3}];
 assert.equal(TD.stats(t,s).range,before.range*.75);assert.equal(TD.stats(t,s).damage,before.damage);assert.equal(TD.stats(t,s).interval,before.interval);assert.equal(TD.guardianTargetPreview(s,t).type,'siren');
 s.enemies[0].freeze=3;s.enemies[1].sealMuted=3;assert.equal(TD.stats(t,s).range,before.range);assert.equal(TD.guardianTargetPreview(s,t).type,'scout');
 s.enemies[1].sealMuted=0;assert.equal(TD.stats(t,s).range,before.range*.75);TD.step(s,.05);assert.equal(s.enemies[2].hp,500);assert.ok(s.enemies[0].hp<500||s.enemies[1].hp<500);
 const silence=TD.create(0);silence.gold=500;TD.place(silence,'exorcist',11);TD.startWave(silence);silence.spawnQueue=[];silence.enemies=[{id:1,type:'siren',hp:500,maxHp:500,progress:1}];TD.step(silence,.05);assert.ok(silence.enemies[0].sealMuted>0);assert.equal(TD.sirenSource(silence,silence.towers[0]),null);
});

test('Pearl Sentinel protects other guardians from Siren range loss, no self or time lock benefit',()=>{
 const s=TD.create(0);s.gold=900;for(const [type,c] of [['spirit',11],['pearl',12],['pearl',1],['spirit',44]])assert.equal(TD.place(s,type,c),'');
 const [a,p,q,far]=s.towers;const base=TD.stats(a,s).range,pearlBase=TD.stats(p,s).range;TD.startWave(s);s.spawnQueue=[];s.enemies=[{id:1,type:'siren',hp:1000,maxHp:1000,progress:1}];
 assert.equal(TD.pearlSource(s,a),p);assert.equal(TD.stats(a,s).range,base);assert.equal(TD.pearlSource(s,p),q);q.timeLock=2;assert.equal(TD.pearlSource(s,p),null);assert.equal(TD.stats(p,s).range,pearlBase*.75);q.timeLock=0;assert.equal(TD.pearlSource(s,far),null);
 p.timeLock=2;assert.equal(TD.pearlSource(s,a),q);assert.equal(TD.stats(a,s).range,base);q.timeLock=2;assert.equal(TD.pearlSource(s,a),null);assert.equal(TD.stats(a,s).range,base*.75);
 const data=TD.checkpoint(TD.create(0));assert.ok(TD.restore(data));
});

test('Pearl planning recommends newly protected guardians without spending or changing formation',()=>{
 const s=TD.create(0);s.gold=900;TD.place(s,'spirit',11);TD.place(s,'frost',12);TD.place(s,'sun',14);
 const before=JSON.stringify(s),plan=TD.deploymentPlan(s,'pearl',1);assert.deepEqual(plan.pearlAura,[{cell:11,already:false},{cell:12,already:false}]);assert.equal(plan.pearlRadius,1.8);
 const suggestions=TD.placementSuggestions(s,'pearl');assert.ok(suggestions[0].newPearl>=2);assert.equal(JSON.stringify(s),before);
 TD.place(s,'pearl',1);const overlap=TD.deploymentPlan(s,'pearl',2);assert.ok(overlap.pearlAura.filter(o=>o.already).length>=2);
});

test('Coral Choir fixed Mira wins with genuinely protected guardian range, nonstacking timer',()=>{
 const s=TD.create(0,{mode:'practice',fixedKit:true,scenario:'coralChoir'});assert.equal(s.hero.type,'mira');TD.moveHero(s,21);
 for(const [type,c] of [['pearl',11],['spirit',12],['pearl',14],['frost',34],['tide',35]])assert.equal(TD.place(s,type,c),'');
 for(let w=1;w<=3;w++){if(w===3)for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);TD.startWave(s);
  for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);if(s.hero.skillCd<=0&&s.enemies.length>=3){const p=TD.point(s,s.enemies[0]);TD.heroSkill(s,Math.floor(p.y)*10+Math.floor(p.x));}}
 }
 assert.equal(s.phase,'won');assert.equal(s.lives,s.maxLives);assert.ok(s.practiceStats.pearlProtectedTime>=6);assert.equal(TD.practiceObjective(s).complete,true);
 const q=TD.create(0,{mode:'practice',fixedKit:true,scenario:'coralChoir'});q.gold=900;for(const [type,c]of [['pearl',11],['spirit',12],['pearl',13],['frost',14]])TD.place(q,type,c);TD.startWave(q);q.spawnQueue=[];q.enemies=[{id:1,type:'siren',hp:1000,maxHp:1000,progress:2,freeze:5}];for(const t of q.towers)t.cooldown=99;TD.step(q,.1);assert.equal(q.practiceStats.pearlProtectedTime,0);q.enemies[0].freeze=0;TD.step(q,.1);assert.equal(q.practiceStats.pearlProtectedTime,.1);
});

test('Reef King actual Pearl-protected direct hits interrupt unique chorus, failure restores shield',()=>{
 assert.ok(TD.waveQueue(139,0,'survival').includes('reefking'));assert.ok(!TD.waveQueue(138,0,'survival').includes('reefking'));assert.ok(TD.isBoss('reefking'));
 const s=TD.create(0,{hero:null});s.gold=1000;for(const [type,c]of [['pearl',11],['spirit',12],['frost',1]])assert.equal(TD.place(s,type,c),'');
 TD.startWave(s);s.spawnQueue=[];const e={id:100,type:'reefking',hp:1100,maxHp:1720,shield:0,maxShield:0,progress:1,freeze:30};s.enemies=[e];
 for(const t of s.towers)t.cooldown=100;
 TD.step(s,.05);assert.equal(e.reefCharge,4);
 s.towers[1].cooldown=0;TD.step(s,.05);assert.equal(e.reefSources.length,1);
 s.towers[1].cooldown=0;TD.step(s,.05);assert.equal(e.reefSources.length,1);
 s.towers[2].cooldown=0;TD.step(s,.05);assert.equal(e.reefCharge,0);assert.ok(e.reefBroken);
 const f=TD.create(0,{hero:null});TD.startWave(f);f.spawnQueue=[];let boss={id:100,type:'reefking',hp:1000,maxHp:1720,shield:0,maxShield:0,progress:1,freeze:30,reefCharge:.1,reefSources:[]};f.enemies=[boss];TD.step(f,.1);assert.equal(boss.shield,275);assert.equal(boss.reefBroken,false);
});

test('Pearl Court real fixed-kit victory and two Pearl Chorus interruptions',()=>{
 const s=TD.createReefTrial();assert.equal(s.hero.type,'mira');assert.ok(s.quickTrial);
 for(const [t,c] of [['pearl',13],['spirit',14],['frost',34],['tide',35],['pearl',44],['spirit',45]])assert.equal(TD.place(s,t,c),'');
 for(let w=1;w<=3;w++){if(w>1)for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);TD.startWave(s);for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);const e=s.enemies.find(e=>e.type==='reefking')||s.enemies[0];if(e){const p=TD.point(s,e),cell=Math.floor(p.y)*10+Math.floor(p.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&(s.enemies.length>=3||e.type==='reefking'))TD.heroSkill(s,cell);}}}
 assert.equal(s.phase,'won');assert.equal(s.lives,s.maxLives);assert.equal(s.practiceStats.reefChoruses,2);assert.equal(TD.practiceObjective(s).complete,true);
});

test('Coral Sanctum full Story and Elite campaigns win with true Pearl tactics and 3 stars',()=>{
 for(const difficulty of ['normal','hard']){
  const s=TD.create(22,{hero:'mira',difficulty});
  const buy=type=>{const best=TD.placementSuggestions(s,type)[0];return best?TD.place(s,type,best.cell):'no tile'};
  for(const type of ['pearl','spirit','frost','exorcist','prism','sun','gate','tide','hunter'])assert.equal(buy(type),'');
  for(let w=1;w<=42;w++){
   if(s.relicChoices.length)TD.chooseRelic(s,s.lives<s.maxLives&&s.relicChoices.includes('ward')?'ward':s.relicChoices.includes('fury')?'fury':s.relicChoices[0]);
   if(w>1){for(const type of ['hunter','obsidian','rift','thunder','phoenix','harp','nova','tide','beacon','pearl'])if(!s.towers.some(t=>t.type===type)&&s.gold>=TD.TOWERS[type].cost)assert.equal(buy(type),'');const cap=w<=12?17:w<=20?24:37;while(s.gold>=165&&s.towers.length<cap)if(buy(['frost','hunter','spirit','gate','flame','pearl'][s.towers.length%6]))break;for(const t of s.towers)if(t.level<5&&s.gold>=TD.upgradeCost(t)){if(t.level===3&&!t.spec)TD.specialize(s,t.cell,['nova','thunder'].includes(t.type)?'spread':'focus');TD.upgrade(s,t.cell);}}
   for(const t of s.towers){if(t.type==='exorcist'||t.type==='hunter')TD.setTarget(s,t.cell,'support');else if(t.type==='obsidian')TD.setTarget(s,t.cell,'repairable');else if(['prism','rift'].includes(t.type))TD.setTarget(s,t.cell,'linked');}
   assert.ok(TD.startWave(s));let i=0;while(s.phase==='wave'&&i++<40000){TD.step(s,.05);const e=s.enemies.find(e=>TD.isBoss(e.type))||s.enemies[0];if(e){const p=TD.point(s,e),cell=Math.floor(p.y)*10+Math.floor(p.x);if(s.hero.moveCd<=0){if(e.type==='leviathan'&&e.abyssCharge>0){const away=Array.from({length:80},(_,i)=>i).sort((a,b)=>Math.hypot(TD.xy(b).x-p.x,TD.xy(b).y-p.y)-Math.hypot(TD.xy(a).x-p.x,TD.xy(a).y-p.y))[0];TD.moveHero(s,away);}else TD.moveHero(s,cell);}if(s.hero.skillCd<=0&&(TD.isBoss(e.type)||s.enemies.length>=3))TD.heroSkill(s,cell);}}
   assert.equal(s.phase,w===42?'won':'build','wave '+w+' '+difficulty);
  }
  assert.equal(s.lives,s.maxLives);assert.equal(TD.stars(s),3);
 }
});
test('Coral Sanctum has 28 contiguous tiles and legal terrain, Reef King final boss',()=>{
 const s=TD.create(22);assert.equal(s.path.length,28);assert.equal(s.pathSet.size,28);
 for(const cell of TD.MAPS[22].buildTerrain.cells)assert.ok(!s.pathSet.has(cell));
 for(const cell of TD.MAPS[22].pathTerrain.cells)assert.ok(s.pathSet.has(cell));
 assert.deepEqual(TD.campaignBosses(22),[{wave:21,type:'solar'},{wave:32,type:'leviathan'},{wave:42,type:'reefking'}]);assert.ok(TD.waveQueue(28,22).includes('siren'));
});

test('Reef chorus tiles indicate actual in-range protected direct attackers and unique recorded hits',()=>{
 const s=TD.create(0);s.gold=1000;for(const [type,c]of [['pearl',11],['spirit',12],['frost',1],['bell',2],['spirit',79]])assert.equal(TD.place(s,type,c),'');
 TD.startWave(s);s.spawnQueue=[];const e={id:100,type:'reefking',hp:1000,maxHp:1720,progress:1,reefCharge:4,reefSources:[]};s.enemies=[e];const before=JSON.stringify(s),tiles=TD.reefChorusTiles(s);assert.equal(tiles[12],1);assert.equal(tiles[1],1);assert.equal(tiles[2],0);assert.equal(tiles[11],0);assert.equal(tiles[79],0);assert.equal(JSON.stringify(s),before);
 e.reefSources=[s.towers[1].id];assert.equal(TD.reefChorusTiles(s)[12],2);s.towers[2].timeLock=2;assert.equal(TD.reefChorusTiles(s)[1],0);e.reefCharge=0;assert.equal(TD.reefChorusTiles(s),null);
});

test('Oathbreaker targets bosses and grants extra actual direct damage only during active charge',()=>{
 const simulate=charge=>{const s=TD.create(0);s.gold=600;TD.place(s,'oath',11);assert.equal(s.towers[0].target,'boss');TD.startWave(s);s.spawnQueue=[];s.enemies=[{id:1,type:'reefking',hp:1000,maxHp:1600,progress:1,freeze:30,reefCharge:charge,reefSources:[]},{id:2,type:'scout',hp:1000,maxHp:1000,progress:2,freeze:30}];assert.equal(TD.guardianTargetPreview(s,s.towers[0]).type,'reefking');TD.step(s,.05);assert.equal(s.enemies[1].hp,1000);return 1000-s.enemies[0].hp;};
 const regular=simulate(0),charged=simulate(4);assert.ok(regular>0);assert.ok(Math.abs(charged/regular-1.6)<1e-6);
 assert.ok(!TD.bossCharging({type:'reefking',hp:100,reefCharge:0,reefRecover:2}));assert.ok(!TD.bossCharging({type:'scout',hp:100,reefCharge:3}));
});

test('Oath Watch wins three actual waves with genuine charged-boss bonus strikes',()=>{
 const s=TD.create(0,{mode:'practice',fixedKit:true,scenario:'oathWatch'});assert.equal(s.hero.type,'ren');TD.moveHero(s,21);
 for(const [t,c] of [['pearl',11],['oath',12],['oath',1],['frost',34],['tide',35],['flame',42],['spirit',45],['pearl',44],['prism',13]])assert.equal(TD.place(s,t,c),'');
 for(let w=1;w<=3;w++){if(w>1)for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);TD.startWave(s);for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);const e=s.enemies.find(e=>TD.isBoss(e.type))||s.enemies[0];if(e){const p=TD.point(s,e),cell=Math.floor(p.y)*10+Math.floor(p.x);if(s.hero.moveCd<=0){if(e.type==='leviathan'&&e.abyssCharge>0)TD.moveHero(s,79);else TD.moveHero(s,cell);}if(s.hero.skillCd<=0&&(s.enemies.length>=3||TD.isBoss(e.type)))TD.heroSkill(s,cell);}}}
 assert.equal(s.phase,'won');assert.equal(s.lives,s.maxLives);assert.ok(s.practiceStats.oathChargeHits>=4);assert.equal(TD.practiceObjective(s).complete,true);
});

test('Aiko Beacon Weave boosts real range temporarily, not stacks, no empty cast or time lock bypass',()=>{
 const s=TD.create(0,{hero:'aiko'});s.gold=900;TD.place(s,'spirit',11);TD.place(s,'pearl',12);TD.place(s,'spirit',79);TD.startWave(s);s.spawnQueue=[];s.hero.cooldown=99;s.enemies=[{id:1,type:'scout',hp:10000,maxHp:10000,progress:1,freeze:50}];const [a,b,far]=s.towers;const base=TD.stats(a,s);b.timeLock=3;
 assert.match(TD.heroSkill(s,79),/Target/);assert.equal(s.hero.skillCd,0);assert.ok(!a.aikoRange);
 assert.equal(TD.heroSkill(s,21),'');assert.equal(a.aikoRange,4);assert.equal(b.aikoRange,4);assert.equal(b.timeLock,3);assert.ok(!far.aikoRange);assert.equal(TD.stats(a,s).range,base.range*1.2);assert.equal(TD.stats(a,s).damage,base.damage);assert.equal(TD.stats(a,s).interval,base.interval);
 s.hero.skillCd=0;TD.heroSkill(s,21);assert.equal(a.aikoRange,4);for(let i=0;i<41;i++)TD.step(s,.1);assert.ok(a.aikoRange<=1e-8);assert.equal(TD.stats(a,s).range,base.range);
});

test('Aiko aim preview counts real enemies and affected guardians without mutation or phantom casts',()=>{
 const s=TD.create(0,{hero:'aiko'});s.gold=900;TD.place(s,'spirit',11);TD.place(s,'pearl',12);TD.place(s,'spirit',79);TD.startWave(s);s.spawnQueue=[];s.enemies=[{id:1,type:'scout',hp:1000,maxHp:1000,progress:1}];const before=JSON.stringify(s);
 const count=TD.aikoSupportArea(s);assert.equal(count[21],2);assert.equal(count[79],0);assert.equal(JSON.stringify(s),before);
 assert.equal(TD.heroSkill(s,21),'');assert.equal(TD.aikoSupportArea(s),null);assert.equal(s.towers.filter(t=>t.aikoRange>0).length,2);
});

test('Beacon Network actual hits beyond normal range and perfect three-wave Aiko victory',()=>{
 const s=TD.create(0,{mode:'practice',fixedKit:true,scenario:'beaconNetwork'});assert.equal(s.hero.type,'aiko');TD.moveHero(s,21);
 for(const [t,c] of [['spirit',0],['blade',11],['blade',13],['spirit',5],['frost',34],['tide',35],['weaver',12],['spirit',44],['blade',10]])assert.equal(TD.place(s,t,c),'');
 for(let w=1;w<=3;w++){if(w===3)for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);TD.startWave(s);for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);if(s.hero.skillCd<=0&&s.enemies.length){const best=Array.from({length:80},(_,c)=>c).map(c=>{const o=TD.xy(c),targets=s.enemies.filter(e=>Math.hypot(TD.point(s,e).x-o.x,TD.point(s,e).y-o.y)<=2.1);const score=s.towers.filter(t=>Math.hypot(TD.xy(t.cell).x-o.x,TD.xy(t.cell).y-o.y)<=2.1&&targets.some(e=>{const p=TD.point(s,e),q=TD.xy(t.cell),r=TD.stats(t,s).range,d=Math.hypot(p.x-q.x,p.y-q.y);return d>r&&d<=r*1.2})).length;return [c,targets.length?score:0]}).sort((a,b)=>b[1]-a[1])[0];if(best[1]>=1)TD.heroSkill(s,best[0]);}}}
 assert.equal(s.phase,'won');assert.equal(s.lives,s.maxLives);assert.ok(s.practiceStats.aikoExtendedHits>=4);assert.equal(TD.practiceObjective(s).complete,true);
});

test('Opal Manta first hero skill ward is consumed once; normal attacks and statuses remain real',()=>{
 assert.ok(TD.waveQueue(142,0,'survival').includes('opal'));assert.ok(!TD.waveQueue(141,0,'survival').includes('opal'));assert.ok(TD.waveQueue(26,22).includes('opal'));
 const s=TD.create(0,{hero:'yuki'});TD.startWave(s);s.spawnQueue=[];const e={id:1,type:'opal',hp:500,maxHp:500,progress:1,freeze:30};s.enemies=[e];assert.ok(TD.opalWarded(e));const power=TD.heroCombatStats(s.hero,s).skillDamage;
 TD.heroSkill(s,21);assert.equal(e.hp,500-power*.4);assert.ok(e.freeze>0);assert.ok(!TD.opalWarded(e));
 s.hero.skillCd=0;TD.heroSkill(s,21);assert.equal(e.hp,500-power*1.4);assert.ok(!TD.opalWarded(e));
 const f=TD.create(0);f.gold=500;TD.place(f,'spirit',11);TD.startWave(f);f.spawnQueue=[];const foe={id:1,type:'opal',hp:500,maxHp:500,progress:1,freeze:30};f.enemies=[foe];TD.step(f,.05);assert.equal(foe.hp,457);assert.ok(TD.opalWarded(foe));
});

test('Moon Etcher actually removes Opal Ward and buffs next skill, not basic attack or stacking',()=>{
 const s=TD.create(0,{hero:'akira'});s.gold=600;TD.place(s,'etcher',11);TD.startWave(s);s.spawnQueue=[];s.hero.cooldown=99;const e={id:1,type:'opal',hp:1000,maxHp:1000,progress:1,freeze:30};s.enemies=[e];TD.step(s,.05);assert.ok(!TD.opalWarded(e));assert.ok(TD.etcherMarked(e));assert.equal(e.hp,981);
 s.towers[0].cooldown=0;TD.step(s,.05);assert.equal(e.hp,962);assert.ok(e.etcherTime<=3.5);
 s.hero.cell=21;s.hero.cooldown=0;s.towers[0].cooldown=99;TD.step(s,.05);assert.ok(TD.etcherMarked(e));
 const hp=e.hp,power=TD.heroCombatStats(s.hero,s).skillDamage;TD.heroSkill(s,21);assert.ok(Math.abs(hp-e.hp-power*1.25)<1e-6);assert.ok(!TD.etcherMarked(e));
 s.hero.skillCd=0;const hp2=e.hp;TD.heroSkill(s,21);assert.ok(Math.abs(hp2-e.hp-power)<1e-6);
});

test('Opal Etching actual ward breaks and marked hero hits, perfect 3 wave victory',()=>{
 const s=TD.create(0,{mode:'practice',fixedKit:true,scenario:'opalEtching'});assert.equal(s.hero.type,'aiko');TD.moveHero(s,21);
 for(const [t,c] of [['etcher',11],['etcher',12],['etcher',34],['frost',44],['tide',35],['weaver',1],['spirit',45]])assert.equal(TD.place(s,t,c),'');
 for(let w=1;w<=3;w++){if(w===3)for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);TD.startWave(s);for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);if(s.hero.skillCd<=0&&s.enemies.length){const best=Array.from({length:80},(_,c)=>[c,s.enemies.filter(e=>TD.etcherMarked(e)&&Math.hypot(TD.point(s,e).x-TD.xy(c).x,TD.point(s,e).y-TD.xy(c).y)<=2.1).length]).sort((a,b)=>b[1]-a[1])[0];if(best[1]>=2)TD.heroSkill(s,best[0]);}}}
 assert.equal(s.phase,'won');assert.equal(s.lives,s.maxLives);assert.equal(s.practiceStats.opalEtched,6);assert.equal(s.practiceStats.etcherSkills,4);assert.equal(TD.practiceObjective(s).complete,true);
});

test('Opal Sphinx genuinely needs marked skill during the one charge, failure summons two Opal Mantas',()=>{
 assert.ok(TD.waveQueue(151,0,'survival').includes('sphinx'));assert.ok(TD.isBoss('sphinx'));
 const s=TD.create(0,{hero:'aiko'});s.gold=600;TD.place(s,'etcher',11);TD.startWave(s);s.spawnQueue=[];s.hero.cooldown=99;const e={id:1,type:'sphinx',hp:990,maxHp:1830,progress:1,freeze:30};s.enemies=[e];s.towers[0].cooldown=99;TD.step(s,.05);assert.equal(e.sphinxCharge,5);TD.heroSkill(s,21);assert.ok(e.sphinxCharge>0);
 s.hero.skillCd=0;s.towers[0].cooldown=0;TD.step(s,.05);assert.ok(TD.etcherMarked(e));TD.heroSkill(s,21);assert.equal(e.sphinxCharge,0);assert.ok(e.sphinxBroken);assert.ok(!TD.etcherMarked(e));assert.equal(s.enemies.filter(x=>x.type==='opal').length,0);
 const f=TD.create(0);TD.startWave(f);f.spawnQueue=[];const boss={id:99,type:'sphinx',hp:900,maxHp:1830,progress:1,freeze:30,sphinxStage:1,sphinxCharge:.1};f.enemies=[boss];TD.step(f,.1);assert.equal(f.enemies.filter(x=>x.type==='opal').length,2);assert.equal(boss.sphinxBroken,false);
});

test('Opal Court true fixed Aiko victory and marked skill riddle interruption',()=>{
 const s=TD.createSphinxTrial();assert.equal(s.hero.type,'aiko');assert.ok(s.quickTrial);
 for(const [t,c] of [['etcher',13],['frost',34],['tide',35],['spirit',44],['etcher',45],['pearl',14]])assert.equal(TD.place(s,t,c),'');
 for(let w=1;w<=3;w++){if(w>1)for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);TD.startWave(s);for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);const e=s.enemies.find(e=>e.type==='sphinx')||s.enemies[0];if(e){const p=TD.point(s,e),cell=Math.floor(p.y)*10+Math.floor(p.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&e.type==='sphinx'&&e.sphinxCharge>0&&TD.etcherMarked(e))TD.heroSkill(s,cell);}}}
 assert.equal(s.phase,'won');assert.equal(s.lives,s.maxLives);assert.equal(s.practiceStats.sphinxRiddles,1);assert.equal(TD.practiceObjective(s).complete,true);
});

test('Opal Cathedral 30 contiguous tiles, legal lantern/sigil terrain and actual three boss forecast',()=>{
 const s=TD.create(23);assert.equal(s.path.length,30);assert.equal(s.pathSet.size,30);
 for(const cell of TD.MAPS[23].buildTerrain.cells)assert.ok(!s.pathSet.has(cell));
 for(const cell of TD.MAPS[23].pathTerrain.cells)assert.ok(s.pathSet.has(cell));
 assert.deepEqual(TD.campaignBosses(23),[{wave:22,type:'lunar'},{wave:34,type:'reefking'},{wave:44,type:'sphinx'}]);assert.ok(TD.waveQueue(30,23).includes('opal'));
});
test('Opal Cathedral complete Story and Elite campaigns with 3 stars and actual marked boss tactics',()=>{
 for(const difficulty of ['normal','hard']){
  const s=TD.create(23,{hero:'aiko',difficulty}),buy=type=>{const best=TD.placementSuggestions(s,type)[0];return best?TD.place(s,type,best.cell):'no tile'};
  for(const type of ['frost','spirit','spirit','etcher','pearl','exorcist','flame','gate','sun','hunter','tide','oath','weaver'])if(s.gold>=TD.TOWERS[type].cost)assert.equal(buy(type),'');
  for(let w=1;w<=44;w++){
   if(s.relicChoices.length)TD.chooseRelic(s,s.lives<s.maxLives&&s.relicChoices.includes('ward')?'ward':s.relicChoices.includes('fury')?'fury':s.relicChoices[0]);
   if(w>1){for(const type of ['hunter','obsidian','rift','thunder','phoenix','harp','nova','tide','beacon','pearl','oath','etcher'])if(!s.towers.some(t=>t.type===type)&&s.gold>=TD.TOWERS[type].cost)assert.equal(buy(type),'');const cap=w<=12?18:w<=22?25:37;while(s.gold>=165&&s.towers.length<cap)if(buy(['frost','hunter','spirit','gate','flame','pearl','etcher'][s.towers.length%7]))break;for(const t of s.towers)if(t.level<5&&s.gold>=TD.upgradeCost(t)){if(t.level===3&&!t.spec)TD.specialize(s,t.cell,['nova','thunder'].includes(t.type)?'spread':'focus');TD.upgrade(s,t.cell)}}
   for(const t of s.towers)if(t.type==='exorcist'||t.type==='hunter')TD.setTarget(s,t.cell,'support');else if(t.type==='obsidian')TD.setTarget(s,t.cell,'repairable');else if(t.type==='etcher')TD.setTarget(s,t.cell,'boss');
   assert.ok(TD.startWave(s));for(let i=0;i<40000&&s.phase==='wave';i++){TD.step(s,.05);const e=s.enemies.find(e=>TD.isBoss(e.type))||s.enemies[0];if(e){const p=TD.point(s,e),cell=Math.floor(p.y)*10+Math.floor(p.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&(e.type==='sphinx'?(e.sphinxCharge>0&&TD.etcherMarked(e)):(TD.isBoss(e.type)||s.enemies.length>=3)))TD.heroSkill(s,cell);}}
   assert.equal(s.phase,w===44?'won':'build','wave '+w+' '+difficulty);
  }
  assert.equal(s.lives,s.maxLives);assert.equal(TD.stars(s),3);
 }
});

test('Lantern Devourer actual pulse removes range weave only in radius, silence and freeze protect it',()=>{
 assert.ok(TD.waveQueue(156,0,'survival').includes('devourer'));assert.ok(!TD.waveQueue(152,0,'survival').includes('devourer'));
 for(const w of [18,26,40])assert.ok(TD.waveQueue(w,23).includes('devourer'));
 assert.ok(TD.supportEnemy('devourer'));const s=TD.create(0,{hero:'aiko'});s.gold=600;TD.place(s,'spirit',11);TD.place(s,'spirit',79);TD.startWave(s);s.spawnQueue=[];
 const near=TD.towerAt(s,11),far=TD.towerAt(s,79),base=TD.stats(near,s).range;near.aikoRange=4;far.aikoRange=4;
 const d={id:40,type:'devourer',hp:500,maxHp:500,progress:1.5,devourerCooldown:.01};s.enemies=[d];s.hero.cooldown=99;near.cooldown=99;far.cooldown=99;
 TD.step(s,.05);assert.equal(near.aikoRange,0);assert.equal(TD.stats(near,s).range,base);assert.ok(far.aikoRange>0&&TD.devourerPulsing(d));
 for(const stop of ['freeze','sealMuted']){d[stop]=1;d.devourerCooldown=.01;near.aikoRange=4;TD.step(s,.05);assert.ok(near.aikoRange>0);d[stop]=0;}
});

test('Opal Spear deals 50 percent bonus only for active Moon Etcher marks, without consuming them',()=>{
 const s=TD.create(0,{hero:null});s.gold=600;assert.equal(TD.place(s,'opalspear',11),'');const t=TD.towerAt(s,11);
 const restored=TD.restore(TD.checkpoint(s));assert.equal(TD.towerAt(restored,11).type,'opalspear');TD.startWave(s);s.spawnQueue=[];
 const e={id:77,type:'scout',hp:1000,maxHp:1000,progress:1,freeze:30,etcherTime:3};s.enemies=[e];TD.step(s,.05);assert.equal(1000-e.hp,46.5);assert.ok(e.etcherTime>0&&e.etcherTime<3);
 e.etcherTime=0;t.cooldown=0;const hp=e.hp;TD.step(s,.05);assert.equal(hp-e.hp,31);
});

test('Opal Spear Etched priority chooses active marks, falls back to First, persists and never applies to other guardians',()=>{
 const s=TD.create(0,{hero:null});s.gold=500;TD.place(s,'opalspear',11);TD.place(s,'blade',12);const t=TD.towerAt(s,11);assert.equal(t.target,'etched');assert.equal(TD.setTarget(s,12,'etched'),false);
 assert.equal(TD.towerAt(TD.restore(TD.checkpoint(s)),11).target,'etched');TD.startWave(s);s.spawnQueue=[];TD.towerAt(s,12).cooldown=99;
 const a={id:77,type:'scout',progress:1.8,hp:500,maxHp:500,freeze:30},b={id:78,type:'shield',progress:1.5,hp:500,maxHp:500,freeze:30,etcherTime:3};s.enemies=[a,b];
 assert.equal(TD.guardianTargetPreview(s,t).type,'shield');assert.ok(TD.guardianTargetPreview(s,t,true).conditions.includes('Opal Spear bonus +50%'));TD.step(s,.05);assert.equal(500-b.hp,46.5);assert.equal(a.hp,500);
 b.etcherTime=0;t.cooldown=0;assert.equal(TD.guardianTargetPreview(s,t).type,'scout');TD.step(s,.05);assert.equal(500-a.hp,31);
});

test('Opal Vanguard reference fixed-kit wins three actual waves with six distinct marked Opal Spear hits',()=>{
 const s=TD.create(0,{mode:'practice',scenario:'opalVanguard',fixedKit:true});assert.equal(s.hero.type,'aiko');TD.moveHero(s,21);
 for(const [type,cell]of [['etcher',11],['opalspear',12],['etcher',34],['opalspear',35],['exorcist',1],['exorcist',13],['frost',44],['weaver',45],['tide',14],['spirit',24]])assert.equal(TD.place(s,type,cell),'');
 for(let w=1;w<=3;w++){if(w>1)for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);assert.ok(TD.startWave(s));for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);if(s.hero.skillCd<=0&&s.enemies.length){const e=s.enemies.find(e=>e.type==='devourer'&&!TD.etcherMarked(e))||s.enemies.find(e=>!TD.etcherMarked(e));if(e){const p=TD.point(s,e);TD.heroSkill(s,Math.floor(p.y)*10+Math.floor(p.x));}}}}
 assert.equal(s.phase,'won');assert.equal(s.lives,s.maxLives);assert.ok(s.practiceStats.opalspearHits>=6,JSON.stringify(s.practiceStats));assert.ok(TD.practiceObjective(s).complete);
});

test('Opal Spear and Moon Etcher planning uses exact overlapping tile centers, ranks shared routes and never changes formation',()=>{
 const s=TD.create(0);s.gold=800;TD.place(s,'etcher',11);const before=JSON.stringify(s);const plan=TD.deploymentPlan(s,'opalspear',12);
 const other=TD.towerAt(s,11),r=TD.stats(other,s).range,origin=TD.xy(11);
 const exact=plan.covered.filter(([x,y])=>Math.hypot(x+.5-origin.x,y+.5-origin.y)<=r);
 assert.deepEqual(plan.markOverlapTiles,exact);assert.ok(exact.length>0);assert.equal(TD.deploymentPlan(s,'opalspear',79).markOverlapTiles.length,0);
 const best=TD.placementSuggestions(s,'opalspear')[0];assert.equal(best.markOverlap,Math.max(...Array.from({length:80},(_,c)=>TD.deploymentPlan(s,'opalspear',c)?.markOverlapTiles.length||0)));
 assert.equal(JSON.stringify(s),before);TD.place(s,'opalspear',12);assert.ok(TD.deploymentPlan(s,'etcher',13).markOverlapTiles.length>0);
});

test('Prism Oracle Threefold Rite requires all three actual guardian roles, grants nonstacking shield on failure',()=>{
 assert.equal(Object.keys(TD.TOWER_ROLES).length,Object.keys(TD.TOWERS).length);assert.ok(TD.waveQueue(163,0,'survival').includes('prismoracle'));assert.ok(!TD.waveQueue(143,0,'survival').includes('prismoracle'));
 const s=TD.create(0,{hero:null});s.gold=1000;for(const [type,cell]of [['spirit',11],['blade',12],['frost',13],['etcher',1]])assert.equal(TD.place(s,type,cell),'');
 TD.startWave(s);s.spawnQueue=[];const e={id:80,type:'prismoracle',hp:1250,maxHp:1980,shield:0,maxShield:0,progress:1.5,freeze:30};s.enemies=[e];for(const t of s.towers)t.cooldown=99;TD.step(s,.05);assert.ok(e.oracleCharge>0);
 s.towers[0].cooldown=0;s.towers[1].cooldown=0;TD.step(s,.05);assert.deepEqual(e.oracleRoles,['damage']);assert.ok(e.oracleCharge>0);
 s.towers[2].cooldown=0;s.towers[3].cooldown=0;TD.step(s,.05);assert.equal(e.oracleCharge,0);assert.equal(e.oracleBroken,true);assert.equal(e.oracleRoles.length,3);
 e.hp=500;e.oracleRecover=0;for(const t of s.towers)t.cooldown=99;TD.step(s,.05);assert.ok(e.oracleCharge>0&&e.oracleStage===2);e.oracleCharge=.01;TD.step(s,.05);assert.equal(e.shield,280);assert.equal(e.oracleBroken,false);
});

test('Oracle Court reference wins three waves with two actual distinct-role rites broken',()=>{
 const s=TD.createOracleTrial();assert.equal(s.hero.type,'ren');assert.equal(s.towers.length,3);
 for(const [type,cell]of [['frost',13],['etcher',34],['spirit',35],['oath',14],['exorcist',44],['tide',45],['opalspear',24],['frost',2],['weaver',25]]){assert.equal(TD.place(s,type,cell),'');TD.setTarget(s,cell,'boss')}
 for(let w=1;w<=3;w++){if(w>1)for(const t of s.towers)if(t.level<3&&s.gold>=TD.upgradeCost(t))TD.upgrade(s,t.cell);assert.ok(TD.startWave(s));for(let i=0;i<50000&&s.phase==='wave';i++){TD.step(s,.05);const e=s.enemies.find(e=>e.type==='prismoracle')||s.enemies[0];if(e){const p=TD.point(s,e),cell=Math.floor(p.y)*10+Math.floor(p.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&s.enemies.length>=3&&e.type!=='prismoracle')TD.heroSkill(s,cell);}}}
 assert.equal(s.phase,'won');assert.equal(s.lives,s.maxLives);assert.equal(s.practiceStats.oracleRites,2,JSON.stringify(s.practiceStats));assert.ok(TD.practiceObjective(s).complete);
});

test('Threefold Citadel new real route, terrain and boss forecast',()=>{
 const s=TD.create(24);assert.equal(s.path.length,33);assert.equal(s.pathSet.size,33);
 for(const cell of TD.MAPS[24].buildTerrain.cells)assert.ok(!s.pathSet.has(cell));
 for(const cell of TD.MAPS[24].pathTerrain.cells)assert.ok(s.pathSet.has(cell));
 assert.deepEqual(TD.campaignBosses(24),[{wave:23,type:'solar'},{wave:36,type:'sphinx'},{wave:46,type:'prismoracle'}]);
 assert.ok(TD.waveQueue(34,24).includes('devourer'));assert.ok(TD.waveQueue(34,24).includes('nullscribe'));
});
test('Threefold Citadel full Story and Elite campaign win with intact shrine',()=>{
 for(const difficulty of ['normal','hard']){
  const s=TD.create(24,{hero:'aiko',difficulty}),buy=type=>{const best=TD.placementSuggestions(s,type)[0];return best?TD.place(s,type,best.cell):'no tile'};
  for(const type of ['frost','spirit','spirit','etcher','opalspear','pearl','exorcist','flame','gate','sun','hunter','tide','oath','weaver'])if(s.gold>=TD.TOWERS[type].cost)assert.equal(buy(type),'');
  for(let w=1;w<=46;w++){
   if(s.relicChoices.length)TD.chooseRelic(s,s.lives<s.maxLives&&s.relicChoices.includes('ward')?'ward':s.relicChoices.includes('fury')?'fury':s.relicChoices[0]);
   if(w>1){for(const type of ['hunter','obsidian','rift','thunder','phoenix','harp','nova','tide','beacon','pearl','oath','etcher','opalspear'])if(!s.towers.some(t=>t.type===type)&&s.gold>=TD.TOWERS[type].cost)assert.equal(buy(type),'');const cap=w<=12?18:w<=22?25:37;while(s.gold>=165&&s.towers.length<cap)if(buy(['frost','hunter','spirit','gate','flame','pearl','etcher','opalspear'][s.towers.length%8]))break;for(const t of s.towers)if(t.level<5&&s.gold>=TD.upgradeCost(t)){if(t.level===3&&!t.spec)TD.specialize(s,t.cell,['nova','thunder'].includes(t.type)?'spread':'focus');TD.upgrade(s,t.cell)}}
   for(const t of s.towers)if(t.type==='exorcist'||t.type==='hunter')TD.setTarget(s,t.cell,'support');else if(t.type==='obsidian')TD.setTarget(s,t.cell,'repairable');else if(t.type==='etcher'||t.type==='frost')TD.setTarget(s,t.cell,'boss');
   assert.ok(TD.startWave(s));for(let i=0;i<40000&&s.phase==='wave';i++){TD.step(s,.05);const e=s.enemies.find(e=>TD.isBoss(e.type))||s.enemies[0];if(e){const p=TD.point(s,e),cell=Math.floor(p.y)*10+Math.floor(p.x);if(s.hero.moveCd<=0)TD.moveHero(s,cell);if(s.hero.skillCd<=0&&(e.type==='sphinx'?(e.sphinxCharge>0&&TD.etcherMarked(e)):(TD.isBoss(e.type)||s.enemies.length>=3)))TD.heroSkill(s,cell);}}
   assert.equal(s.phase,w===46?'won':'build','wave '+w+' '+difficulty);
  }
  assert.equal(s.lives,s.maxLives);assert.equal(TD.stars(s),3);
 }
});
