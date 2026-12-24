"""Guardian role filters do not place, sell, select or alter campaign checkpoints."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    before=page.evaluate('()=>({...localStorage})')
    cards=page.locator('.td-towers button')
    roles=page.get_by_role('group',name='Guardian roles')
    expect(cards).to_have_count(32)
    for role,n in [('Damage',13),('Control',5),('Support',14)]:
        button=roles.get_by_role('button',name=role)
        button.tap()
        expect(button).to_be_focused()
        expect(button).to_have_attribute('aria-pressed','true')
        expect(cards).to_have_count(n)
        expect(page.locator('.td-guardian-filter-note')).to_contain_text('Selection: Blade Guardian')
        assert page.evaluate('()=>({...localStorage})')==before
    page.locator('[data-td-type="sun"]').tap()
    expect(page.locator('.td-guardian-filter-note')).to_contain_text('Selection: Sun Herald')
    page.locator('[data-td-cell="11"]').tap()
    expect(page.locator('#td-gold')).to_have_text('115')
    expect(cards).to_have_count(14)
    roles.get_by_role('button',name='All').tap()
    expect(cards).to_have_count(32)
    expect(page.locator('.td-guardian-filter-note')).to_contain_text('Selection: Sun Herald')
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
    assert not errors,errors
    b.close()
    print('Guardian role filters, explicit selection, keyboard focus, touch purchase and save safety verified.')
