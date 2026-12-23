"""Saved plan library inspection and explicit removal cannot touch campaign state."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-cell="11"]').tap();page.get_by_role('button',name='Review formation').tap();page.get_by_role('button',name='Save blueprint').tap()
    page.locator('[data-td-action="campaign"]').tap()
    expect(page.locator('[data-td-map="0"]')).to_contain_text('Blueprint · 1 guardians')
    lib=page.get_by_role('region',name='Saved formation blueprints')
    lib.get_by_role('button',name='Saved blueprints · 1').tap();lib.get_by_role('button',name='View plan').tap()
    expect(lib).to_contain_text('Blade Guardian · 2, 2 · First')
    snapshot=page.evaluate("()=>localStorage.getItem('play-earn-td-save-v1')")
    lib.get_by_role('button',name='Remove plan').tap();lib.get_by_role('button',name='Keep blueprint').tap()
    expect(lib).to_contain_text('Sakura Gate');lib.get_by_role('button',name='Remove plan').tap();lib.get_by_role('button',name='Delete blueprint').tap()
    expect(lib).to_contain_text('Blueprint removed.');expect(page.locator('[data-td-map="0"]')).not_to_contain_text('Blueprint ·')
    assert page.evaluate("()=>localStorage.getItem('play-earn-td-save-v1')")==snapshot
    page.reload();page.locator('[data-game="tower"]').tap();expect(page.locator('[data-td-map="0"]')).not_to_contain_text('Blueprint ·')
    page.locator('[data-td-action="resume"]').tap();assert page.evaluate('()=>game.td.towers.length===1&&game.td.towers[0].type==="blade"')
    assert not errors,errors
    b.close()
    print('Saved plan library, removal confirmation, untouched checkpoint and reload verified.')
