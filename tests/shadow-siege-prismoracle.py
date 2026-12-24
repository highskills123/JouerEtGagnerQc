"""Prism Oracle actual Survival spawn, role-based rite, alternate art and failure shield."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
 b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
 page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
 errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
 page.add_init_script("""const c=CanvasRenderingContext2D.prototype,d=c.drawImage;c.drawImage=function(img,...args){if(img?.src?.endsWith('/td-enemy-atlas.svg')){if(args[1]===4672)window.oracleDrawn=true;if(args[1]===4736)window.oracleChargeDrawn=true;}return d.call(this,img,...args)}""")
 page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.get_by_role('button',name='Open codex').tap()
 expect(page.locator('[data-codex-enemy="prismoracle"]')).to_contain_text('one damage, one control and one support guardian')
 page.locator('[data-td-action="survival"]').tap();page.evaluate('()=>{game.td.wave=162;game.td.gold=1000;render()}')
 for kind,cell in [('spirit',11),('blade',12),('frost',13),('etcher',1)]:
  page.locator(f'[data-td-type="{kind}"]').tap();page.locator(f'[data-td-cell="{cell}"]').tap()
 page.get_by_role('button',name='Scout next wave').tap();expect(page.locator('#td-wave-intel')).to_contain_text('Threefold Rite')
 page.locator('[data-td-action="wave"]').tap()
 page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='prismoracle')&&s.elapsed<140&&s.phase==='wave'){s.lives=s.maxLives;TowerDefense.step(s,.05)}const e=s.enemies.find(e=>e.type==='prismoracle');e.progress=1.5;e.freeze=50;e.hp=e.maxHp*.8;s.enemies=[e];s.spawnQueue=[];s.hero.cooldown=99;s.towers.forEach(t=>t.cooldown=99);s.paused=true;render()}""")
 page.wait_for_function('()=>window.oracleDrawn')
 page.evaluate("""()=>{const s=game.td,e=s.enemies[0];e.hp=e.maxHp*.64;e.oracleStage=0;e.oracleCharge=0;e.oracleRecover=0;s.paused=false;TowerDefense.step(s,.05);s.paused=true;render()}""")
 page.wait_for_function('()=>window.oracleChargeDrawn')
 expect(page.locator('#td-boss-phase')).to_contain_text('Threefold rite charging');expect(page.locator('#td-boss-countdown')).to_have_text('3.6s');expect(page.locator('#td-eclipse-alert')).to_have_text('Threefold Rite · ○ Damage · ○ Control · ○ Support')
 page.evaluate("""()=>{const s=game.td;s.paused=false;s.towers[0].cooldown=s.towers[1].cooldown=0;TowerDefense.step(s,.05);s.paused=true;render()}""")
 expect(page.locator('#td-eclipse-alert')).to_have_text('Threefold Rite · ✓ Damage · ○ Control · ○ Support')
 page.evaluate("""()=>{const s=game.td;s.paused=false;s.towers[2].cooldown=s.towers[3].cooldown=0;TowerDefense.step(s,.05);s.paused=true;render()}""")
 expect(page.locator('#td-boss-phase')).to_have_text('Rite interrupted')
 page.evaluate("""()=>{const s=game.td,e=s.enemies[0];s.paused=false;e.hp=e.maxHp*.29;e.oracleRecover=0;s.towers.forEach(t=>t.cooldown=99);TowerDefense.step(s,.05);e.oracleCharge=.01;TowerDefense.step(s,.05);s.paused=true;render()}""")
 expect(page.locator('#td-boss-phase')).to_have_text('Prism shield raised');expect(page.get_by_role('meter',name='Prism Oracle shield')).to_be_visible()
 assert page.evaluate('()=>game.td.enemies[0].shield===280')
 assert not errors,errors
 b.close()
 print('Prism Oracle actual wave and art, three distinct roles, real charge countdown and failure shield verified.')
