/* Original manga-themed tower defense. No dependencies, network or cash economy. */
(function(root){'use strict';
const COLS=10,ROWS=8,CELL=60,WAVES=10;
const TOWERS={
 blade:{name:'Blade Guardian',symbol:'⚔',cost:70,damage:21,range:1.65,interval:.58,color:'#ffbd72',desc:'Fast single-target strikes'},
 frost:{name:'Frost Mage',symbol:'❄',cost:105,damage:15,range:2.1,interval:.88,color:'#78e5ff',desc:'Slows enemies for 2 seconds'},
 spirit:{name:'Spirit Archer',symbol:'✦',cost:125,damage:43,range:2.65,interval:1.1,color:'#fc83cb',desc:'Long-range spirit arrows'},
 nova:{name:'Nova Shrine',symbol:'✹',cost:155,damage:31,range:1.85,interval:1.15,color:'#bda4ff',desc:'Area damage against groups'}
};
const ENEMIES={
 scout:{name:'Shadow',hp:35,speed:1.12,bounty:12,color:'#e299ff',symbol:'◆',leak:1},
 swift:{name:'Wisp',hp:27,speed:1.8,bounty:11,color:'#8de8ff',symbol:'✧',leak:1},
 armor:{name:'Oni',hp:112,speed:.7,bounty:24,color:'#ff9b82',symbol:'▲',leak:2},
 boss:{name:'Void Lord',hp:680,speed:.48,bounty:180,color:'#ff547c',symbol:'♛',leak:5}
};
const MAPS=[
 {name:'Sakura Gate',subtitle:'Beginner · winding garden',color:'#db85b4', ground:'#39263e',points:[[0,2],[3,2],[3,5],[6,5],[6,1],[9,1]],scale:1},
 {name:'Moon District',subtitle:'Advanced · night city',color:'#95b8ff',ground:'#242c49',points:[[0,1],[4,1],[4,4],[1,4],[1,6],[7,6],[7,3],[9,3]],scale:1.26},
 {name:'Crimson Shrine',subtitle:'Expert · sacred crossing',color:'#ffa37b',ground:'#472a37',points:[[0,5],[2,5],[2,1],[5,1],[5,6],[8,6],[8,2],[9,2]],scale:1.55}
];
function route(points){const cells=[points[0].slice()];for(let i=1;i<points.length;i++){let [x,y]=cells.at(-1),[tx,ty]=points[i];while(x!==tx||y!==ty){x+=Math.sign(tx-x);y+=Math.sign(ty-y);cells.push([x,y]);}}return cells;}
const pathFor=i=>route(MAPS[i].points);
function create(map=0){if(!Number.isInteger(map)||!MAPS[map])throw Error('Unknown battlefield');const path=pathFor(map);return {map,path,pathSet:new Set(path.map(([x,y])=>y*COLS+x)),towers:[],enemies:[],effects:[],gold:map===0?245:map===1?280:320,lives:15,wave:0,phase:'build',spawnQueue:[],spawnTimer:0,kills:0,elapsed:0,nextId:1,paused:false,speed:1,notice:'Build towers, then start the first wave.'};}
function stats(t){const base=TOWERS[t.type],level=t.level||1;return {...base,damage:Math.round(base.damage*(1+.68*(level-1))),range:base.range+.22*(level-1),interval:base.interval*Math.pow(.89,level-1)};}
const towerAt=(s,cell)=>s.towers.find(t=>t.cell===cell);
const validCell=cell=>Number.isInteger(cell)&&cell>=0&&cell<COLS*ROWS;
const upgradeCost=t=>Math.round(TOWERS[t.type].cost*(t.level===1?.8:1.3));
function place(s,type,cell){
 if(!['build','wave'].includes(s.phase))return 'Battle is over.';
 if(!TOWERS[type]||!validCell(cell)||s.pathSet.has(cell))return 'Choose an empty build tile, off the enemy path.';
 if(towerAt(s,cell))return 'That tile already has a tower.';
 if(s.gold<TOWERS[type].cost)return 'Not enough battle gold.';
 s.gold-=TOWERS[type].cost;s.towers.push({id:s.nextId++,type,cell,level:1,cooldown:0,spent:TOWERS[type].cost});return '';
}
function upgrade(s,cell){if(!['build','wave'].includes(s.phase))return 'Battle is over.';const t=towerAt(s,cell);if(!t)return 'Select a tower.';if(t.level>=3)return 'Max level reached.';const cost=upgradeCost(t);if(s.gold<cost)return 'Not enough battle gold.';s.gold-=cost;t.spent+=cost;t.level++;return '';}
function sell(s,cell){if(!['build','wave'].includes(s.phase))return 'Battle is over.';const t=towerAt(s,cell);if(!t)return 'Select a tower.';s.gold+=Math.floor(t.spent*.6);s.towers=s.towers.filter(x=>x!==t);return '';}
function waveQueue(w){const queue=[];for(let i=0;i<5+w*2;i++){queue.push(w>=4&&i%7===5?'armor':w>=2&&i%4===2?'swift':'scout');}if(w===5||w===8)queue.push('armor','armor');if(w===10)queue.push('boss');return queue;}
function startWave(s){
 if(s.phase!=='build'||s.wave>=WAVES)return false;
 s.wave++;s.phase='wave';s.spawnQueue=waveQueue(s.wave);s.spawnTimer=.45;s.notice=s.wave===10?'Final wave — Void Lord incoming!':'Wave '+s.wave+' incoming!';
 return true;
}
function spawn(s,type){const base=ENEMIES[type],factor=MAPS[s.map].scale*(1+.13*(s.wave-1));const hp=Math.round(base.hp*factor);s.enemies.push({id:s.nextId++,type,hp,maxHp:hp,progress:0,slow:0});}
function point(s,e){const p=s.path,idx=Math.min(p.length-2,Math.max(0,Math.floor(e.progress))),f=Math.max(0,Math.min(1,e.progress-idx));return {x:p[idx][0]+(p[idx+1][0]-p[idx][0])*f+.5,y:p[idx][1]+(p[idx+1][1]-p[idx][1])*f+.5};}
const xy=cell=>({x:cell%COLS+.5,y:Math.floor(cell/COLS)+.5});
const dist=(a,b)=>Math.hypot(a.x-b.x,a.y-b.y);
function step(s,dt){
 if(s.phase!=='wave'||s.paused||!Number.isFinite(dt)||dt<=0)return;
 dt=Math.min(dt,.1);s.elapsed+=dt;s.effects=s.effects.filter(f=>(f.ttl-=dt)>0);
 s.spawnTimer-=dt;
 while(s.spawnQueue.length&&s.spawnTimer<=0){spawn(s,s.spawnQueue.shift());s.spawnTimer+=Math.max(.34,.88-s.wave*.043);}
 for(const t of s.towers){
  t.cooldown=Math.max(0,t.cooldown-dt);if(t.cooldown>0)continue;
  const spec=stats(t),origin=xy(t.cell);
  const candidates=s.enemies.filter(e=>e.hp>0&&dist(origin,point(s,e))<=spec.range).sort((a,b)=>b.progress-a.progress);
  if(!candidates.length)continue;const target=candidates[0],p=point(s,target);
  t.cooldown=spec.interval;t.aim=p;
  if(t.type==='nova'){for(const e of s.enemies){if(e.hp>0&&dist(p,point(s,e))<=.9)e.hp-=spec.damage;}}
  else{target.hp-=spec.damage;if(t.type==='frost')target.slow=2;}
  s.effects.push({from:origin,to:p,color:spec.color,kind:t.type,ttl:.22});
 }
 const surviving=[];
 for(const e of s.enemies){
  if(e.hp<=0){s.kills++;s.gold+=ENEMIES[e.type].bounty;s.effects.push({to:point(s,e),kind:'burst',ttl:.3,color:ENEMIES[e.type].color});continue;}
  e.progress+=ENEMIES[e.type].speed*(e.slow>0?.58:1)*dt;e.slow=Math.max(0,e.slow-dt);
  if(e.progress>=s.path.length-1){s.lives=Math.max(0,s.lives-ENEMIES[e.type].leak);}else surviving.push(e);
 }
 s.enemies=surviving;
 if(s.lives<=0){s.phase='lost';s.notice='The shrine has fallen.';return;}
 if(!s.enemies.length&&!s.spawnQueue.length){
  if(s.wave===WAVES){s.phase='won';s.notice='The realm is safe!';return;}
  const bonus=40+s.wave*8;s.gold+=bonus;s.phase='build';s.effects=[];s.notice='Wave cleared! +'+bonus+' battle gold. Build or upgrade for the next wave.';
 }
}
const api={COLS,ROWS,CELL,WAVES,TOWERS,ENEMIES,MAPS,create,stats,point,xy,place,upgrade,sell,towerAt,upgradeCost,startWave,step,pathFor,waveQueue};
if(typeof module!=='undefined')module.exports=api;else root.TowerDefense=api;
})(globalThis);
