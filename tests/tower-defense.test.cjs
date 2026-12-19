const test=require('node:test'),assert=require('node:assert/strict'),TD=require('../assets/web/tower-defense.js');
const finishWave=s=>{let n=0;while(s.phase==='wave'&&n++<40000)TD.step(s,.05);assert.ok(n<40000,'wave ends');};
const coverage=(s,c,r)=>{const p=TD.xy(c);return s.path.reduce((v,[x,y])=>v+(Math.hypot(p.x-x-.5,p.y-y-.5)<=r?1:0),0)};
function buy(s,type){
 const cells=Array.from({length:80},(_,i)=>i).filter(i=>!s.pathSet.has(i)&&!TD.towerAt(s,i)).sort((a,b)=>coverage(s,b,TD.TOWERS[type].range)-coverage(s,a,TD.TOWERS[type].range));
 return TD.place(s,type,cells[0]);
}
test('three original maps have contiguous paths and valid build cells',()=>{
 assert.equal(TD.MAPS.length,3);
 for(let m=0;m<3;m++){const s=TD.create(m);assert.equal(s.path[0][0],0);assert.equal(s.path.at(-1)[0],9);assert.equal(s.pathSet.size,s.path.length);for(let i=1;i<s.path.length;i++){const a=s.path[i-1],b=s.path[i];assert.equal(Math.abs(a[0]-b[0])+Math.abs(a[1]-b[1]),1);assert.ok(b[0]>=0&&b[0]<10&&b[1]>=0&&b[1]<8);}}assert.throws(()=>TD.create(99));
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
