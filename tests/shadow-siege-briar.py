"""Briar Herald actual spawn, atlas, scout and selective death gift."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""const c=CanvasRenderingContext2D.prototype,d=c.drawImage;c.drawImage=function(img,...args){if(img?.src?.endsWith('/td-enemy-atlas.svg')&&args[1]===3776)window.briarDrawn=true;return d.call(this,img,...args)}""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.get_by_role('button',name='Open codex').tap()
    expect(page.locator('[data-codex-enemy="briar"]')).to_contain_text('40-point shield')
    page.locator('[data-td-action="survival"]').tap();page.evaluate('()=>{game.td.wave=99;render()}')
    page.get_by_role('button',name='Scout next wave').tap();expect(page.locator('#td-wave-intel')).to_contain_text('Briar Herald grants 40-point shields')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='briar')&&s.elapsed<100&&s.phase==='wave'){s.lives=s.maxLives;TowerDefense.step(s,.05)}const e=s.enemies.find(e=>e.type==='briar');e.progress=1.4;s.enemies=[e];s.spawnQueue=[];s.hero.cooldown=99;s.paused=true;render()}""")
    page.wait_for_function('()=>window.briarDrawn')
    assert page.evaluate("""()=>{const s=game.td,e=s.enemies[0];e.hp=0;const a={id:999,type:'scout',progress:1.5,hp:900,maxHp:900,shield:0,maxShield:0},z={id:998,type:'shield',progress:1.5,hp:900,maxHp:900,shield:0,maxShield:55};s.enemies.push(a,z);s.paused=false;TowerDefense.step(s,.025);s.paused=true;return a.shield===40&&a.maxShield===40&&z.shield===0&&z.maxShield===55}""")
    assert not errors,errors
    b.close()
    print('Briar Herald real Survival spawn, art and selective death shield verified.')
