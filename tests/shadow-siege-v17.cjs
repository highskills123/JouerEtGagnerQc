const assert=require('node:assert/strict');
const TD=require('../assets/web/tower-defense.js');
let count=0;
function test(name,fn){fn();count++;console.log('PASS '+name);}
for(let i=0;i<TD.MAPS.length;i++)for(const difficulty of Object.keys(TD.DIFFICULTIES))test('map '+i+' '+difficulty,()=>{
 const s=TD.create(i,{difficulty,hero:'akira',rank:20,gear:4,loot:15,skills:{attack:5,magic:5,support:5}});
 assert(s.path.length>0);for(const [x,y] of s.path){assert(x>=0&&x<TD.COLS&&y>=0&&y<TD.ROWS);}
 for(let w=1;w<=s.totalWaves;w++)for(const k of TD.waveQueue(w,i))assert(TD.ENEMIES[k]);
 const saved=TD.restore(TD.checkpoint(s));assert(saved);assert.equal(saved.hero.loot,15);assert.equal(saved.hero.skills.attack,5);
 const cell=Array.from({length:TD.COLS*TD.ROWS},(_,n)=>n).find(n=>!s.pathSet.has(n));assert.equal(TD.place(s,'blade',cell),'');assert(TD.startWave(s));
 for(let j=0;j<24000&&s.phase==='wave';j++)TD.step(s,.025);
 assert.notEqual(s.phase,'wave');assert(Number.isFinite(s.gold));assert(Number.isFinite(s.lives));
});
test('survival waves',()=>{const s=TD.create(0,{mode:'survival',hero:'yuki'});assert.equal(TD.restore(TD.checkpoint(s)).mode,'survival');for(let w=1;w<=250;w++){const q=TD.waveQueue(w,0,'survival');assert(q.length<=71);assert.equal(q.includes('boss'),w%5===0);for(const k of q)assert(TD.ENEMIES[k]);}});
test('invalid saves',()=>{assert.equal(TD.restore(null),null);const s=TD.checkpoint(TD.create(0));assert.equal(TD.restore({...s,map:'0'}),null);assert.equal(TD.restore({...s,towers:[null]}),null);});
console.log(count+' tests passed');
