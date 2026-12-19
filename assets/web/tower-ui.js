(function(root){'use strict';
const TD=root.TowerDefense;
let raf=null,last=0,acc=0,active=null,canvas=null,context=null,base=null,imgs={},artReady=false;
function loadArt(){if(artReady||typeof Image==='undefined')return;artReady=true;for(const name of ['blade','frost','spirit','nova','scout','swift','armor','boss']){const img=new Image();img.onload=()=>{imgs[name]=img;};img.src=(root.location?.pathname?.endsWith('PREVIEW_US.html')?'assets/web/art/':'art/')+'td-'+name+'.webp';}}
function progress(){try{return JSON.parse(localStorage.getItem('play-earn-td-campaign-v1'))||{};}catch{return {};}}
function record(s){const p=progress(),k=String(s.map);p[k]=Math.max(p[k]||0,s.lives);try{localStorage.setItem('play-earn-td-campaign-v1',JSON.stringify(p));}catch{}}
function choose(){const p=progress();return '<section class="td-campaign"><div class="td-hero"><span class="td-emblem">✦</span><div><h2>SHADOW SIEGE</h2><p>Defend the realm from the shadow army.</p></div></div><h3>Select battlefield</h3>'+TD.MAPS.map((m,i)=>'<button class="td-level td-map-'+i+'" data-td-map="'+i+'"><div class="td-map-art"><span>'+['✿','☾','⛩'][i]+'</span></div><div><strong>'+m.name+'</strong><small>'+m.subtitle+'</small><small>10 waves · '+(p[i]?'Best: '+p[i]+'/15 lives':'Not cleared')+'</small></div><b>›</b></button>').join('')+'<p class="legal">Victory earns 25 cosmetic arcade coins, within the daily limit. Battle gold stays in this game.</p></section>';}
function settle(g){
 if(!g?.td||g.finished||!['won','lost'].includes(g.td.phase))return false;
 g.finished=true;g.score=g.td.phase==='won'?3:0;if(g.td.phase==='won')record(g.td);return true;
}
function html(g){
 if(!g.td)return choose();settle(g);
 const s=g.td,map=TD.MAPS[s.map];
 if(g.finished)return '<section class="td-result card"><div class="td-trophy">'+(s.phase==='won'?'✦':'◈')+'</div><h2>'+(s.phase==='won'?'REALM DEFENDED':'SHRINE FALLEN')+'</h2><p>'+map.name+' · Wave '+s.wave+'/10</p><div class="td-results"><span><b>'+s.kills+'</b>Enemies defeated</span><span><b>'+s.lives+'/15</b>Lives left</span></div>'+(s.phase==='won'?(g.awarded?'<h3 class="gold">+25 arcade coins claimed</h3>':root.tdCanClaim()?'<button class="btn wide" data-action="finish">Claim 25 arcade coins</button>':'<p>Daily arcade coin limit reached.</p>'):'<p>No reward for a defeat. Try a different tower setup.</p>')+'<button class="btn secondary wide" data-td-map="'+s.map+'">Play again</button><button class="btn outline wide" data-td-action="campaign">Select battlefield</button><button class="btn outline wide" data-nav="games">Back to arcade</button></section>';
 const selected=TD.towerAt(s,g.tdCell);
 return '<section class="td-game"><div class="td-game-head"><div><h2>'+map.name+'</h2><small>Protect the shrine · 10 waves</small></div><button class="td-mini" data-td-action="campaign">Maps</button></div><div class="td-hud"><div><small>WAVE</small><b id="td-wave">'+s.wave+'/10</b></div><div><small>GOLD</small><b id="td-gold" class="gold">'+s.gold+'</b></div><div><small>SHRINE</small><b id="td-lives">'+s.lives+'/15</b></div><div><small>KOS</small><b id="td-kills">'+s.kills+'</b></div></div><div class="td-field" style="--map-color:'+map.color+'"><canvas id="td-canvas" width="600" height="480" aria-label="Battlefield"></canvas><div class="td-grid">'+Array.from({length:TD.COLS*TD.ROWS},(_,i)=>'<button class="td-cell '+(s.pathSet.has(i)?'td-path':'')+'" data-td-cell="'+i+'" aria-label="'+(s.pathSet.has(i)?'Enemy path':'Build tile')+' '+(i%TD.COLS+1)+', '+(Math.floor(i/TD.COLS)+1)+'" '+(s.pathSet.has(i)?'disabled':'')+'></button>').join('')+'</div><div class="td-entry">IN</div><div class="td-pause-overlay" id="td-paused" '+(s.paused?'':'hidden')+'>PAUSED</div></div><div class="td-wave-controls"><button class="btn td-launch" data-td-action="wave" '+(s.phase==='wave'?'disabled':'')+'>'+(s.phase==='wave'?'Wave in progress':s.wave===0?'Start wave 1':'Start wave '+(s.wave+1))+'</button><button class="td-mini" data-td-action="pause" '+(s.phase!=='wave'?'disabled':'')+'>'+(s.paused?'▶':'Ⅱ')+'</button><button class="td-mini" data-td-action="speed">'+s.speed+'×</button></div><p id="td-notice" class="td-notice">'+root.Core.esc(s.notice)+'</p><div class="td-select"><h3>Deploy guardian</h3><small>Tap a guardian, then a free tile.</small><div class="td-towers">'+Object.entries(TD.TOWERS).map(([id,t])=>'<button class="td-tower '+(g.tdType===id?'active':'')+'" style="--unit:'+t.color+'" data-td-type="'+id+'"><span class="td-unit-art td-unit-'+id+'">'+t.symbol+'</span><strong>'+t.name+'</strong><small>'+t.cost+' gold</small></button>').join('')+'</div><div class="td-description">'+TD.TOWERS[g.tdType].desc+'</div></div>'+(selected?'<div class="td-upgrade card"><div><h3>'+TD.TOWERS[selected.type].name+' · Lv. '+selected.level+'</h3><p>'+TD.stats(selected).damage+' damage · '+TD.stats(selected).range.toFixed(1)+' range</p></div><div><button class="btn secondary" data-td-action="upgrade" '+(selected.level>=3?'disabled':'')+'>'+(selected.level>=3?'Max level':'Upgrade '+TD.upgradeCost(selected))+'</button><button class="btn outline" data-td-action="sell">Sell '+Math.floor(selected.spent*.6)+'</button></div></div>':'')+'<p class="legal">Build on the grass. Tap placed guardians to upgrade or sell. Gold earned from enemies resets each battle.</p></section>';
}
function stop(){if(raf!==null&&typeof cancelAnimationFrame==='function')cancelAnimationFrame(raf);raf=null;active=null;canvas=null;context=null;base=null;last=acc=0;}
function pathDraw(ctx,s){const p=s.path;ctx.beginPath();p.forEach(([x,y],i)=>(i?ctx.lineTo((x+.5)*60,(y+.5)*60):ctx.moveTo((x+.5)*60,(y+.5)*60)));ctx.lineCap='round';ctx.lineJoin='round';ctx.strokeStyle='#100d1c';ctx.lineWidth=59;ctx.stroke();ctx.strokeStyle='#655069';ctx.lineWidth=52;ctx.stroke();ctx.strokeStyle='#96798b';ctx.lineWidth=2;ctx.setLineDash([12,10]);ctx.stroke();ctx.setLineDash([]);}
function circle(c,x,y,r,fill,stroke){c.beginPath();c.arc(x,y,r,0,Math.PI*2);if(fill){c.fillStyle=fill;c.fill();}if(stroke){c.strokeStyle=stroke;c.lineWidth=2;c.stroke();}}
function label(c,text,x,y,color,size){c.font='bold '+size+'px system-ui';c.fillStyle=color;c.textAlign='center';c.textBaseline='middle';c.fillText(text,x,y);}
function drawBase(s){
 const c=document.createElement('canvas');c.width=600;c.height=480;const ctx=c.getContext('2d'),m=TD.MAPS[s.map];
 if(!ctx)return null;ctx.fillStyle=m.ground;ctx.fillRect(0,0,600,480);
 for(let y=0;y<8;y++)for(let x=0;x<10;x++){
  ctx.fillStyle=(x+y)%2?'#ffffff05':'#00000012';ctx.fillRect(x*60+1,y*60+1,58,58);ctx.strokeStyle='#ffffff12';ctx.strokeRect(x*60+.5,y*60+.5,59,59);
  if(!s.pathSet.has(y*10+x)){const cx=x*60+30,cy=y*60+30;circle(ctx,cx,cy,3,m.color+'40');if((x*7+y*3)%6===0){ctx.strokeStyle=m.color+'50';ctx.beginPath();ctx.moveTo(cx-15,cy+13);ctx.lineTo(cx-8,cy+4);ctx.lineTo(cx-4,cy+13);ctx.stroke();}}
 }
 pathDraw(ctx,s);
 const start=s.path[0],end=s.path.at(-1);circle(ctx,start[0]*60+30,start[1]*60+30,20,'#23162f',m.color);label(ctx,'↠',start[0]*60+30,start[1]*60+30,m.color,24);
 circle(ctx,end[0]*60+30,end[1]*60+30,21,'#23162f','#ffd273');label(ctx,'✦',end[0]*60+30,end[1]*60+30,'#ffd273',27);
 return c;
}
function sprite(c,key,x,y,r,color,symbol,level=0){
 circle(c,x,y+5,r+2,'#09061285');circle(c,x,y,r,'#1c1428',color);
 if(imgs[key]){c.save();c.beginPath();c.arc(x,y,r-2,0,Math.PI*2);c.clip();c.drawImage(imgs[key],x-r,y-r,r*2,r*2);c.restore();}
 else label(c,symbol,x,y,color,r*1.2);
 if(level)label(c,'★'.repeat(level),x,y+r+8,'#ffd789',10);
}
function draw(g){
 if(!context||!base)return;const c=context,s=g.td;
 c.clearRect(0,0,600,480);c.drawImage(base,0,0);
 const t=TD.towerAt(s,g.tdCell);
 if(t){const p=TD.xy(t.cell);circle(c,p.x*60,p.y*60,TD.stats(t).range*60,TD.TOWERS[t.type].color+'1a',TD.TOWERS[t.type].color+'88');}
 for(const unit of s.towers){const p=TD.xy(unit.cell),spec=TD.TOWERS[unit.type];sprite(c,unit.type,p.x*60,p.y*60,23,spec.color,spec.symbol,unit.level);}
 for(const enemy of s.enemies){const p=TD.point(s,enemy),e=TD.ENEMIES[enemy.type],r=enemy.type==='boss'?24:enemy.type==='armor'?17:13,x=p.x*60,y=p.y*60;
 sprite(c,enemy.type,x,y,r,enemy.slow>0?'#78e5ff':e.color,e.symbol);
 c.fillStyle='#170d21';c.fillRect(x-r,y-r-9,r*2,5);c.fillStyle=enemy.hp>enemy.maxHp*.4?'#78e5a8':'#ff6487';c.fillRect(x-r,y-r-9,r*2*Math.max(0,enemy.hp/enemy.maxHp),5);
 }
 for(const f of s.effects){const a=f.from,b=f.to;c.save();c.globalAlpha=Math.min(1,f.ttl*5);if(a){c.strokeStyle=f.color;c.lineWidth=4;c.shadowColor=f.color;c.shadowBlur=12;c.beginPath();c.moveTo(a.x*60,a.y*60);c.lineTo(b.x*60,b.y*60);c.stroke();}circle(c,b.x*60,b.y*60,f.kind==='nova'?40:f.kind==='burst'?19:8,null,f.color);c.restore();}
}
function mount(g,rerender){stop();if(!g?.td||g.finished||typeof requestAnimationFrame!=='function'||typeof document.createElement!=='function')return;
 canvas=document.getElementById('td-canvas');if(!canvas)return;context=canvas.getContext('2d');if(!context)return;active=g;loadArt();base=drawBase(g.td);const state=g.td;
 const el=id=>document.getElementById(id),write=(id,v)=>{const e=el(id);if(e&&e.textContent!==String(v))e.textContent=v;};
 function loop(now){
  if(active!==g)return;
  const dt=last?Math.min(.15,(now-last)/1000):0;last=now;
  if(!document.hidden&&!state.paused&&state.phase==='wave'){acc+=dt*state.speed;while(acc>=.025){TD.step(state,.025);acc-=.025;if(state.phase!=='wave')break;}}
  write('td-wave',state.wave+'/10');write('td-gold',state.gold);write('td-lives',state.lives+'/15');write('td-kills',state.kills);write('td-notice',state.notice);
  if(settle(g)){stop();rerender();return;}
  const launch=document.querySelector('[data-td-action="wave"]');if(launch){launch.disabled=state.phase==='wave';launch.textContent=state.phase==='wave'?'Wave in progress':'Start wave '+(state.wave+1);}
  const pause=document.querySelector('[data-td-action="pause"]');if(pause)pause.disabled=state.phase!=='wave';
  draw(g);raf=requestAnimationFrame(loop);
 }
 draw(g);raf=requestAnimationFrame(loop);
}
function handle(g,d){
 if(!g||g.type!=='tower')return false;
 if(d.tdMap!==undefined){const n=Number(d.tdMap);if(!Number.isInteger(n)||!TD.MAPS[n])return true;if(g.td&&!g.finished&&g.td.wave>0&&!confirm('Leave this battle and start again?'))return true;
  g.td=TD.create(n);g.tdType='blade';g.tdCell=null;g.finished=false;g.awarded=false;g.score=0;return true;}
 if(d.tdAction==='campaign'){if(g.td&&!g.finished&&g.td.wave>0&&!confirm('Leave this battle?'))return true;g.td=null;g.finished=false;g.awarded=false;g.score=0;return true;}
 if(!g.td||g.finished)return false;const s=g.td;
 if(d.tdType&&TD.TOWERS[d.tdType]){g.tdType=d.tdType;g.tdCell=null;s.notice='Tap a free tile to deploy '+TD.TOWERS[g.tdType].name+'.';return true;}
 if(d.tdCell!==undefined){const n=Number(d.tdCell);if(!Number.isInteger(n)||n<0||n>=TD.COLS*TD.ROWS||s.pathSet.has(n))return true;
 if(TD.towerAt(s,n)){g.tdCell=n;s.notice='Guardian selected.';}else{const err=TD.place(s,g.tdType,n);g.tdCell=err?null:n;s.notice=err||'Guardian deployed.';}return true;}
 switch(d.tdAction){
  case 'wave':TD.startWave(s);return true;
  case 'speed':s.speed=s.speed===3?1:s.speed+1;return true;
  case 'pause':if(s.phase==='wave')s.paused=!s.paused;return true;
  case 'upgrade':s.notice=TD.upgrade(s,g.tdCell)||'Guardian upgraded!';return true;
  case 'sell':s.notice=TD.sell(s,g.tdCell)||'Guardian sold.';g.tdCell=null;return true;
  default:return false;
 }
}
root.TowerUI={html,mount,stop,handle,settle};
})(globalThis);
