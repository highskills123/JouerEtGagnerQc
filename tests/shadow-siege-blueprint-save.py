"""Save and update a level-one formation blueprint explicitly, with untouched campaign checkpoint."""
import os,json
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-cell="11"]').tap();page.locator('[data-td-target="boss"]').tap()
    page.locator('[data-td-type="frost"]').tap();page.locator('[data-td-cell="12"]').tap()
    page.get_by_role('button',name='Review formation').tap()
    saved=page.evaluate("localStorage.getItem('play-earn-td-save-v1')");gold=page.locator('#td-gold').inner_text()
    panel=page.locator('.td-blueprint');panel.get_by_role('button',name='Save blueprint').tap()
    expect(panel).to_contain_text('Saved: 2 guardians · 175 base gold')
    key='play-earn-td-formation-blueprints-v1';first=page.evaluate("(k)=>localStorage.getItem(k)",key)
    assert json.loads(first)['0']['units'][0]=={'type':'blade','cell':11,'target':'boss'}
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==saved and page.locator('#td-gold').inner_text()==gold
    page.locator('[data-td-formation-cell="11"]').tap();page.locator('[data-td-target="first"]').tap()
    panel.get_by_role('button',name='Update blueprint').tap();panel.get_by_role('button',name='Keep saved blueprint').tap()
    assert page.evaluate("(k)=>localStorage.getItem(k)",key)==first
    panel.get_by_role('button',name='Update blueprint').tap();panel.get_by_role('button',name='Replace blueprint').tap()
    assert json.loads(page.evaluate("(k)=>localStorage.getItem(k)",key))['0']['units'][0]['target']=='first'
    assert not errors,errors
    b.close()
    print('Per-realm blueprint explicit save, cancel/replace and unchanged live formation verified.')
