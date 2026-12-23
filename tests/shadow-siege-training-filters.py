"""Filter the 38 training drills without changing selection or persistent data."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    page.locator('[data-game="tower"]').tap()
    region=page.get_by_role('region',name='Training Grounds')
    filters=region.get_by_role('group',name='Training categories')
    cards=region.locator('[data-td-drill]')
    expect(cards).to_have_count(38)
    before=page.evaluate('()=>({...localStorage})')
    for label,n in [('Basics',4),('Tactics',20),('Bosses',14)]:
        btn=filters.get_by_role('button',name=label);btn.tap()
        expect(btn).to_be_focused();expect(btn).to_have_attribute('aria-pressed','true')
        expect(cards).to_have_count(n);expect(region.locator('.td-drill-selection')).to_contain_text(f'{n} of 38 drills')
        assert page.evaluate('()=>({...localStorage})')==before
    region.locator('[data-td-drill="mistTrial"]').tap()
    expect(region.locator('.td-drill-selection')).to_contain_text('Selected: Mist Court')
    filters.get_by_role('button',name='Basics').tap()
    expect(cards).to_have_count(4)
    expect(region.locator('.td-drill-selection')).to_contain_text('Selected: Mist Court')
    assert page.evaluate('()=>({...localStorage})')==before
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
    assert all(x.bounding_box()['height']>=44 for x in cards.all())
    region.locator('[data-td-kit="fixed"]').tap()
    region.get_by_role('button',name='Start training').tap()
    assert page.evaluate('()=>game.td.mode==="practice"&&game.td.scenario==="mistTrial"&&game.td.fixedKit')
    assert page.evaluate('()=>({...localStorage})')==before
    assert not errors,errors
    b.close()
    print('Thirty-eight training drills filter by category, selection persists and training stays save-safe.')
