"""Actual Undertow spawn, six-frame atlas, scout and move-only recovery aura."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""const c=CanvasRenderingContext2D.prototype,d=c.drawImage;c.drawImage=function(img,...args){if(img?.src?.endsWith('/td-enemy-atlas.svg')&&args[1]===4160)window.undertowDrawn=true;return d.call(this,img,...args)}""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.get_by_role('button',name='Open codex').tap()
    expect(page.locator('[data-codex-enemy="undertow"]')).to_contain_text('65% speed')
    page.locator('[data-td-action="survival"]').tap();page.evaluate('()=>{game.td.wave=119;render()}')
    page.get_by_role('button',name='Scout next wave').tap();expect(page.locator('#td-wave-intel')).to_contain_text('Undertow Eel slows hero movement recovery')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='undertow')&&s.elapsed<100&&s.phase==='wave'){s.lives=s.maxLives;TowerDefense.step(s,.05)}const e=s.enemies.find(e=>e.type==='undertow');e.progress=1;s.hero.cell=s.path[1][1]*10+s.path[1][0];s.hero.cooldown=99;s.enemies=[e];s.spawnQueue=[];s.paused=true;render()}""")
    page.wait_for_function('()=>window.undertowDrawn')
    expect(page.locator('#td-hero-undertow')).to_be_visible()
    assert page.evaluate('()=>TowerDefense.heroMovementRecovery(game.td)===.65')
    page.evaluate('()=>game.td.enemies[0].sealMuted=2')
    expect(page.locator('#td-hero-undertow')).to_be_hidden()
    assert page.evaluate('()=>TowerDefense.heroMovementRecovery(game.td)===1')
    assert not errors,errors
    b.close()
    print('Undertow Eel actual spawn, artwork, scout, move-only aura and silence counter verified.')
