"""Actual new boss spawn, original two-row sprites, Tidal Grasp and escape."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""const c=CanvasRenderingContext2D.prototype,d=c.drawImage;c.drawImage=function(img,...args){if(img?.src?.endsWith('/td-enemy-atlas.svg')){if(args[1]===4032)window.abyssDrawn=true;if(args[1]===4096)window.abyssChargeDrawn=true;}return d.call(this,img,...args)}""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.get_by_role('button',name='Open codex').tap()
    expect(page.locator('[data-codex-enemy="leviathan"]')).to_contain_text('outside 2.6 tiles')
    page.locator('[data-td-action="survival"]').tap();page.evaluate('()=>{game.td.wave=117;render()}')
    page.get_by_role('button',name='Scout next wave').tap();expect(page.locator('#td-wave-intel')).to_contain_text('Tidal Grasp')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='leviathan')&&s.elapsed<140&&s.phase==='wave'){s.lives=s.maxLives;TowerDefense.step(s,.05)}const e=s.enemies.find(e=>e.type==='leviathan');e.progress=1;e.freeze=50;s.enemies=[e];s.spawnQueue=[];s.hero.cell=s.path[1][1]*TowerDefense.COLS+s.path[1][0];s.hero.cooldown=99;s.hero.moveCd=0;s.paused=true;render()}""")
    page.wait_for_function('()=>window.abyssDrawn')
    page.evaluate("""()=>{const s=game.td,e=s.enemies[0];e.hp=e.maxHp*.64;s.paused=false;TowerDefense.step(s,.05);s.paused=true;render()}""")
    page.wait_for_function('()=>window.abyssChargeDrawn')
    expect(page.locator('#td-boss-phase')).to_contain_text('Tidal grasp charging')
    expect(page.locator('#td-eclipse-alert')).to_contain_text('Hero outside 2.6 tiles')
    assert page.evaluate("""()=>{const s=game.td,e=s.enemies[0];s.paused=false;TowerDefense.moveHero(s,79);for(let i=0;i<18;i++)TowerDefense.step(s,.05);s.paused=true;render();return e.abyssBroken&&e.abyssCharge===0}""")
    expect(page.locator('#td-boss-phase')).to_contain_text('Tidal grasp evaded')
    assert not errors,errors
    b.close()
    print('Abyssal Leviathan actual spawn, two original sprite rows, visible charge and sustained retreat verified.')
