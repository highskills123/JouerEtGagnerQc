"""The game's main actions precede settings and remain accessible on mobile."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':390,'height':844},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    modes=page.get_by_role('region',name='Shadow Siege modes')
    expect(modes.get_by_role('button',name='Campaign 25 realms')).to_be_in_viewport()
    expect(modes.get_by_role('button',name='Training Grounds 48 drills')).to_be_in_viewport()
    start=page.get_by_role('button',name='Start next mission')
    backup=page.locator('[data-td-action="exportCampaign"]')
    assert start.evaluate('e=>e.getBoundingClientRect().top')<backup.evaluate('e=>e.getBoundingClientRect().top')
    start.tap();expect(page.locator('#td-canvas')).to_be_in_viewport();page.locator('[data-td-cell="11"]').tap();page.locator('[data-td-action="campaign"]').tap()
    resume=page.locator('[data-td-action="resume"]')
    assert resume.evaluate('e=>e.getBoundingClientRect().top')<backup.evaluate('e=>e.getBoundingClientRect().top')
    page.get_by_role('button',name='Talents').tap();expect(modes).to_have_count(0);expect(backup).to_be_visible()
    page.get_by_role('button',name='Campaign',exact=True).tap();expect(modes).to_be_visible()
    resume.tap();assert page.evaluate('()=>game.td.towers.length===1&&game.td.towers[0].cell===11')
    assert not errors,errors
    b.close()
    print('Hub gameplay actions ahead of settings, mobile visibility and saved formation verified.')
