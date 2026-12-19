const test=require('node:test'),assert=require('node:assert/strict'),vm=require('node:vm'),fs=require('node:fs'),path=require('node:path');
test('canvas render loop, HUD updates and RAF cleanup with simulated frame clock',()=>{
 let callbacks=new Map(),next=0,draws=0;
 const ctx2d=new Proxy({}, {get:(t,k)=>k==='createLinearGradient'||k==='createRadialGradient'?()=>({addColorStop:()=>{}}):t[k]??((...a)=>{draws++}),set:(t,k,v)=>{t[k]=v;return true}});
 const canvas={width:600,height:480,getContext:()=>ctx2d};
 const elements={};for(const id of ['td-wave','td-gold','td-lives','td-kills','td-notice'])elements[id]={textContent:''};elements['td-canvas']=canvas;
 const launch={disabled:false,textContent:''},pause={disabled:false};
 const ctx=vm.createContext({console,document:{hidden:false,getElementById:id=>elements[id],querySelector:s=>s.includes('wave')?launch:pause,createElement:()=>({width:0,height:0,getContext:()=>ctx2d})},
 requestAnimationFrame:f=>{callbacks.set(++next,f);return next},cancelAnimationFrame:id=>callbacks.delete(id),localStorage:{getItem:()=>null,setItem:()=>{}}});
 const dir=path.join(__dirname,'../assets/web');
 for(const file of ['core.js','tower-defense.js','tower-ui.js'])vm.runInContext(fs.readFileSync(path.join(dir,file),'utf8'),ctx);
 vm.runInContext("var g={type:'tower',td:TowerDefense.create(),tdType:'blade',tdCell:null,finished:false};TowerDefense.place(g.td,'blade',11);TowerDefense.startWave(g.td);TowerUI.mount(g,()=>{})",ctx);
 assert.equal(callbacks.size,1);
 for(let n=1;n<=120;n++){const f=[...callbacks.values()][0];callbacks.clear();f(n*16);}
 assert.ok(draws>1000);assert.equal(elements['td-wave'].textContent,'1/10');assert.equal(vm.runInContext('g.td.phase',ctx),'wave');assert.ok(vm.runInContext('g.td.enemies.length>0||g.td.kills>0',ctx));
 vm.runInContext('TowerUI.stop()',ctx);assert.equal(callbacks.size,0);
});
