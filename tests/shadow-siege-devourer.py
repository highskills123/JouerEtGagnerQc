"""Lantern Devourer: genuine wave spawn, original pose and live scoped range dispel."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
 b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
 page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
 errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
 page.add_init_script("""const c=CanvasRenderingContext2D.prototype,d=c.drawImage,f=c.fillText;c.drawImage=function(img,...args){if(img?.src?.endsWith('/td-enemy-atlas.svg')&&args[1]===4608)window.devourerDrawn=true;return d.call(this,img,...args)};c.fillText=function(t,...args){if(t==='◒')window.devourerMark=true;return f.call(this,t,...args)}""")
 page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.get_by_role('button',name='Open codex').tap()
 expect(page.locator('[data-codex-enemy="devourer"]')).to_contain_text('consumes active Beacon Weave range bonuses')
 page.locator('[data-td-hero="aiko"]').tap();page.locator('[data-td-action="survival"]').tap()
 page.evaluate('()=>{game.td.wave=155;render()}')
 page.get_by_role('button',name='Scout next wave').tap();expect(page.locator('#td-wave-intel')).to_contain_text('Lantern Devourer consumes Beacon Weave')
 page.locator('[data-td-action="wave"]').tap()
 page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='devourer')&&s.elapsed<140&&s.phase==='wave'){s.lives=s.maxLives;TowerDefense.step(s,.05)}const e=s.enemies.find(e=>e.type==='devourer');e.progress=1.5;e.freeze=0;e.sealMuted=0;s.enemies=[e];s.spawnQueue=[];s.hero.cooldown=99;s.paused=true;render()}""")
 page.wait_for_function('()=>window.devourerDrawn')
 result=page.evaluate("""()=>{const s=game.td,TD=TowerDefense,e=s.enemies[0];s.paused=false;s.phase='build';s.gold=800;const a=TD.place(s,'spirit',11),b=TD.place(s,'spirit',79);if(a||b)return [a,b];s.phase='wave';const near=TD.towerAt(s,11),far=TD.towerAt(s,79);near.cooldown=99;far.cooldown=99;const base=TD.stats(near,s).range;const cast=TD.heroSkill(s,21);const woven=!cast&&TD.stats(near,s).range>base;far.aikoRange=4;e.devourerCooldown=.01;TD.step(s,.05);const removed=near.aikoRange===0&&TD.stats(near,s).range===base&&far.aikoRange>0&&TD.devourerPulsing(e);e.freeze=1;near.aikoRange=4;e.devourerCooldown=.01;TD.step(s,.05);const protectedBuff=near.aikoRange>0;s.paused=true;render();return [woven,removed,protectedBuff]}""")
 assert result==[True,True,True],result
 page.wait_for_function('()=>window.devourerMark')
 assert not errors,errors
 b.close()
 print('Lantern Devourer actual spawn and atlas, live Beacon Weave dispel and freeze protection verified.')
