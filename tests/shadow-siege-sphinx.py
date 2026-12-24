"""Opal Sphinx actual Survival spawn, two sprite rows and marked hero-skill interruption."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
 b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
 page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
 errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
 page.add_init_script("""const c=CanvasRenderingContext2D.prototype,d=c.drawImage;c.drawImage=function(img,...args){if(img?.src?.endsWith('/td-enemy-atlas.svg')){if(args[1]===4480)window.sphinxDrawn=true;if(args[1]===4544)window.sphinxChargeDrawn=true;}return d.call(this,img,...args)}""")
 page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.get_by_role('button',name='Open codex').tap()
 expect(page.locator('[data-codex-enemy="sphinx"]')).to_contain_text('Moon Etcher mark')
 page.locator('[data-td-hero="aiko"]').tap();page.locator('[data-td-action="survival"]').tap();page.evaluate('()=>{game.td.wave=150;game.td.gold=500;render()}')
 page.locator('[data-td-type="etcher"]').tap();page.locator('[data-td-cell="11"]').tap()
 page.get_by_role('button',name='Scout next wave').tap();expect(page.locator('#td-wave-intel')).to_contain_text('Opal Riddle')
 page.locator('[data-td-action="wave"]').tap()
 page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='sphinx')&&s.elapsed<140&&s.phase==='wave'){s.lives=s.maxLives;TowerDefense.step(s,.05)}const e=s.enemies.find(e=>e.type==='sphinx');e.progress=1;e.freeze=50;s.enemies=[e];s.spawnQueue=[];s.hero.cooldown=99;s.towers[0].cooldown=99;s.paused=true;render()}""")
 page.wait_for_function('()=>window.sphinxDrawn')
 page.evaluate("""()=>{const s=game.td,e=s.enemies[0];e.hp=e.maxHp*.54;s.paused=false;TowerDefense.step(s,.05);s.paused=true;render()}""")
 page.wait_for_function('()=>window.sphinxChargeDrawn')
 expect(page.locator('#td-boss-phase')).to_contain_text('Opal riddle charging');expect(page.locator('#td-eclipse-alert')).to_contain_text('Apply Moon Etcher mark');expect(page.locator('#td-eclipse-alert')).to_contain_text('Hero skill ready')
 page.evaluate("""()=>{const s=game.td;s.paused=false;s.towers[0].cooldown=0;TowerDefense.step(s,.05);s.paused=true;render()}""")
 expect(page.locator('#td-eclipse-alert')).to_contain_text('Marked! Cast hero skill');expect(page.locator('#td-eclipse-alert')).to_contain_text('Mark 3.5s')
 page.evaluate('()=>game.td.hero.skillCd=2.5');expect(page.locator('#td-eclipse-alert')).to_contain_text('Skill ready in 2.5s')
 page.evaluate('()=>game.td.hero.skillCd=0');expect(page.locator('#td-eclipse-alert')).to_contain_text('Hero skill ready')
 page.evaluate("""()=>{const s=game.td;s.paused=false;TowerDefense.heroSkill(s,21);s.paused=true;render()}""")
 expect(page.locator('#td-boss-phase')).to_contain_text('Riddle interrupted')
 assert not errors,errors
 b.close()
 print('Opal Sphinx real spawn, alternate sprite rows, actual Moon Etcher mark and hero skill interrupt verified.')
