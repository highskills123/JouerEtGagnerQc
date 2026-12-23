"""Quick guardian selections include pins, don't spend gold, and keep normal placement."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    quick=page.get_by_role('region',name='Quick guardian selection')
    expect(quick.get_by_role('button',name='Select Blade Guardian · 70 gold')).to_be_visible()
    expect(quick.get_by_role('button',name='Select Blade Guardian · 70 gold')).to_contain_text('Blade')
    assert quick.bounding_box()['y'] < page.locator('.td-hero-panel').bounding_box()['y']
    assert page.evaluate('()=>document.documentElement.scrollWidth===innerWidth')
    before=page.evaluate("localStorage.getItem('play-earn-td-save-v1')")
    page.locator('[data-td-type="cinderblade"]').tap();page.locator('[data-td-toggle-pin="cinderblade"]').tap()
    frost=quick.get_by_role('button',name='Select Frost Mage · 105 gold');frost.tap();expect(frost).to_be_focused();expect(frost).to_have_attribute('aria-pressed','true')
    expect(quick.get_by_role('button',name='Select Cinder Duelist · 150 gold')).to_be_visible()
    expect(quick.get_by_role('button',name='Select Cinder Duelist · 150 gold')).to_contain_text('Cinder')
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==before
    expect(page.locator('#td-gold')).to_have_text('245')
    page.locator('[data-td-cell="11"]').tap();expect(page.locator('#td-gold')).to_have_text('140')
    assert page.evaluate('()=>TowerDefense.towerAt(game.td,11).type==="frost"')
    page.locator('[data-td-action="campaign"]').tap();page.locator('[data-td-action="resume"]').tap()
    expect(quick.get_by_role('button',name='Select Cinder Duelist · 150 gold')).to_be_visible()
    assert page.evaluate('()=>TowerDefense.towerAt(game.td,11).type==="frost"')
    assert not errors,errors
    b.close()
    print('Quick deploy picks, pinned choice, zero implicit spend and restored formation verified.')
