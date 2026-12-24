"""Direct compact hero comparison from profile, separate from saved campaign."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap();page.locator('[data-td-cell="11"]').tap();page.locator('nav [data-nav="profile"]').tap()
    before=page.evaluate('()=>({...localStorage})')
    page.get_by_role('button',name='Compare Shadow Siege heroes').tap()
    expect(page.locator('#td-direct-hero-title')).to_be_focused()
    expect(page.locator('[data-td-hero-comparison]')).to_have_count(7)
    panel=page.locator('.td-hero-compare');panel.get_by_role('button',name='Base kit').tap();expect(panel.get_by_role('button',name='Base kit')).to_have_attribute('aria-pressed','true')
    assert page.evaluate('()=>({...localStorage})')==before
    page.get_by_role('button',name='Back to campaign').tap();expect(page.locator('#ss-hub-title')).to_be_focused()
    expect(page.locator('[data-td-hero-comparison]')).to_have_count(7)
    nav=page.locator('nav [data-nav="profile"]')
    expect(nav).to_be_in_viewport()
    box=nav.bounding_box();x=box['x']+box['width']/2;y=box['y']+box['height']/2
    page.wait_for_function("([x,y])=>document.elementFromPoint(x,y)?.closest('button')?.dataset.nav==='profile'",arg=[x,y])
    page.touchscreen.tap(x,y);expect(nav).to_have_attribute('aria-current','page')
    page.get_by_role('button',name='Resume saved battle').tap()
    assert page.evaluate('()=>game.td.towers[0].cell===11&&game.td.mode==="campaign"')
    assert not errors,errors
    b.close()
    print('Profile direct hero comparison, focus, seven kits and untouched campaign formation verified.')
