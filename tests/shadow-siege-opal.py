"""Opal Manta actual spawn, atlas, scout and one-time skill damage reduction."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
 b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
 page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
 errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
 page.add_init_script("""const c=CanvasRenderingContext2D.prototype,d=c.drawImage;c.drawImage=function(img,...args){if(img?.src?.endsWith('/td-enemy-atlas.svg')&&args[1]===4416)window.opalDrawn=true;return d.call(this,img,...args)}""")
 page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.get_by_role('button',name='Open codex').tap()
 expect(page.locator('[data-codex-enemy="opal"]')).to_contain_text('first hero skill hit deals 60% less')
 page.locator('[data-td-hero="yuki"]').tap();page.locator('[data-td-action="survival"]').tap();page.evaluate('()=>{game.td.wave=141;render()}')
 page.get_by_role('button',name='Scout next wave').tap();expect(page.locator('#td-wave-intel')).to_contain_text('Opal Manta reduces its first hero skill')
 page.locator('[data-td-action="wave"]').tap()
 page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='opal')&&s.elapsed<140&&s.phase==='wave'){s.lives=s.maxLives;TowerDefense.step(s,.05)}const e=s.enemies.find(e=>e.type==='opal');e.progress=1;e.freeze=30;s.enemies=[e];s.spawnQueue=[];s.hero.cooldown=99;s.paused=true;render()}""")
 page.wait_for_function('()=>window.opalDrawn')
 assert page.evaluate("""()=>{const s=game.td,e=s.enemies[0],before=e.hp,power=TowerDefense.heroCombatStats(s.hero,s).skillDamage;s.paused=false;TowerDefense.heroSkill(s,21);const once=Math.abs(before-e.hp-power*.4)<1e-6&&!TowerDefense.opalWarded(e);s.hero.skillCd=0;const next=e.hp;TowerDefense.heroSkill(s,21);s.paused=true;render();return once&&Math.abs(next-e.hp-power)<1e-6}""")
 assert not errors,errors
 b.close()
 print('Opal Manta real spawn, original atlas, scout and one-time actual skill ward consumed.')
