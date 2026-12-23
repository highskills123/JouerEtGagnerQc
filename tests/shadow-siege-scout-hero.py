"""Scout advice from true enemy lineup opens explicit hero movement preview."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.evaluate('()=>{game.td=TowerDefense.create(14,{hero:"ren"});game.td.wave=25;game.td.hero.cell=79;render()}')
    page.get_by_role('button',name='Scout next wave').tap()
    region=page.get_by_role('region',name='Hero tactical advice')
    expect(region).to_contain_text('Hero tactics · Ren');expect(region).to_contain_text('two normal hero hits')
    expect(region).to_contain_text('Scriptorium Sigils')
    before=page.evaluate("localStorage.getItem('play-earn-td-save-v1')")
    region.get_by_role('button',name='Preview hero position').tap()
    expect(page.locator('#td-move')).to_be_focused()
    assert page.evaluate('game.td.hero.cell')==79
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==before
    tile=page.locator('[data-td-cell="22"]');expect(tile.locator('.td-hero-script-tile')).to_have_text('⚔130%')
    tile.tap();assert page.evaluate('game.td.hero.cell')==22
    expect(page.locator('#td-hero-script')).to_contain_text('+30%')
    assert not errors,errors
    b.close()
    print('True wave hero advice, focus, read-only move preview and explicit relocation verified.')
