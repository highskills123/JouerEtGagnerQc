"""Formation review: real placement, purchase-free selection, upgrade, sale and reload."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    review=page.get_by_role('region',name='Deployed formation')
    expect(review).to_contain_text('Formation · 0')
    review.get_by_role('button',name='Review formation').tap();expect(review).to_contain_text('No guardians deployed yet.')
    page.locator('[data-td-cell="11"]').tap()
    page.locator('[data-td-type="frost"]').tap();page.locator('[data-td-cell="12"]').tap()
    expect(review).to_contain_text('Formation · 2')
    expect(review.locator('.td-formation-roles')).to_contain_text('1 Damage')
    expect(review.locator('.td-formation-roles')).to_contain_text('1 Control')
    before=page.evaluate("localStorage.getItem('play-earn-td-save-v1')")
    gold=page.locator('#td-gold').inner_text()
    unit=review.locator('[data-td-formation-cell="11"]');unit.tap();expect(unit).to_be_focused();expect(unit).to_have_attribute('aria-pressed','true')
    expect(page.locator('.td-upgrade h3')).to_contain_text('Blade Guardian')
    expect(unit).to_contain_text('First · Damage')
    review.get_by_role('button',name='Inspect Blade Guardian · Lv. 1').tap()
    expect(page.locator('#td-selected-guardian')).to_be_focused()
    assert page.locator('#td-gold').inner_text()==gold
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==before
    page.locator('[data-td-target="boss"]').tap();expect(unit).to_contain_text('Boss · Damage')
    review.locator('[data-td-formation-cell="12"]').tap()
    expect(page.locator('.td-upgrade h3')).to_contain_text('Frost Mage')
    page.locator('[data-td-action="sell"]').tap();expect(review).to_contain_text('Formation · 1')
    expect(review.locator('[data-td-formation-cell="12"]')).to_have_count(0)
    page.reload();page.locator('[data-game="tower"]').tap();page.locator('[data-td-action="resume"]').tap()
    expect(review).to_contain_text('Formation · 1');review.get_by_role('button',name='Review formation').tap()
    expect(review).to_contain_text('Blade Guardian')
    expect(review.locator('[data-td-formation-cell="11"]')).to_contain_text('Boss · Damage')
    assert not errors,errors
    b.close()
    print('Deployed formation, read-only selection, sale and recovered checkpoint verified.')
