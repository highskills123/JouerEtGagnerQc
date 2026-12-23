"""Frostspire Court direct entry, real fixed kit, save safety and ward objective."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);before=page.evaluate('()=>({...localStorage})')
    page.get_by_role('button',name='Play frostspire challenge').tap()
    expect(page.locator('.td-game-head h2')).to_have_text('Frostspire Citadel')
    expect(page.locator('#td-gold')).to_have_text('1940')
    expect(page.locator('#td-practice-goal')).to_contain_text('crystal wards shattered')
    assert page.evaluate('()=>game.td.fixedKit&&game.td.quickTrial&&game.td.hero.type==="yuki"')
    assert page.evaluate('()=>game.td.towers.map(t=>t.type)')==['rift','prism','glacier']
    assert page.evaluate('()=>({...localStorage})')==before
    page.locator('[data-td-action="campaign"]').tap()
    expect(page.get_by_role('button',name='Play frostspire challenge')).to_be_visible()
    assert page.evaluate('()=>({...localStorage})')==before
    assert not errors,errors
    b.close()
    print('Frostspire featured challenge, actual fixed kit, objective and untouched campaign verified.')
