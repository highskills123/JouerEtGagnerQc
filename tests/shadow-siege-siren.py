"""Actual Coral Siren spawn, new six poses, selected guardian range and live silence."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""const c=CanvasRenderingContext2D.prototype,d=c.drawImage;c.drawImage=function(img,...args){if(img?.src?.endsWith('/td-enemy-atlas.svg')&&args[1]===4224)window.sirenDrawn=true;return d.call(this,img,...args)}""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.get_by_role('button',name='Open codex').tap()
    expect(page.locator('[data-codex-enemy="siren"]')).to_contain_text('attack range by 25%')
    page.locator('[data-td-action="survival"]').tap();page.evaluate('()=>{game.td.wave=129;game.td.gold=650;render()}')
    page.locator('[data-td-type="spirit"]').tap();page.locator('[data-td-cell="11"]').tap()
    page.get_by_role('button',name='Scout next wave').tap();expect(page.locator('#td-wave-intel')).to_contain_text('Coral Siren reduces guardian attack range by 25%')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='siren')&&s.elapsed<100&&s.phase==='wave'){s.lives=s.maxLives;TowerDefense.step(s,.05)}const e=s.enemies.find(e=>e.type==='siren');e.progress=1;s.enemies=[e];s.spawnQueue=[];s.paused=true;render()}""")
    page.wait_for_function('()=>window.sirenDrawn')
    page.locator('[data-td-cell="11"]').tap()
    expect(page.locator('#td-siren-status')).to_be_visible();expect(page.locator('#td-selected-range')).to_have_text('2.0 RNG')
    assert page.evaluate('()=>Math.abs(TowerDefense.stats(game.td.towers[0],game.td).range-2.65*.75)<1e-8')
    page.evaluate('()=>game.td.enemies[0].sealMuted=2')
    expect(page.locator('#td-siren-status')).to_be_hidden();expect(page.locator('#td-selected-range')).to_have_text('2.6 RNG')
    assert not errors,errors
    b.close()
    print('Coral Siren actual spawn, original art, scout and selected range debuff/silence verified.')
