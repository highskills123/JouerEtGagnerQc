"""Sort and filter deployment cards without silently selecting or purchasing."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    before=page.evaluate('()=>({...localStorage})')
    group=page.get_by_role('group',name='Guardian budget and sort')
    sort=group.get_by_role('button',name='Price: low first');affordable=group.get_by_role('button',name='Affordable only')
    cards=page.locator('.td-towers button')
    sort.tap();expect(sort).to_be_focused();expect(sort).to_have_attribute('aria-pressed','true')
    prices=cards.evaluate_all('els=>els.map(e=>TowerDefense.TOWERS[e.dataset.tdType].cost)')
    assert prices==sorted(prices)
    affordable.tap();expect(affordable).to_be_focused()
    assert page.evaluate('()=>({...localStorage})')==before
    page.locator('[data-td-type="harp"]').tap();page.locator('[data-td-cell="11"]').tap()
    expect(page.locator('#td-gold')).to_have_text('95')
    expect(cards).to_have_count(1);expect(cards.first).to_contain_text('Blade Guardian')
    expect(page.locator('.td-guardian-filter-note')).to_contain_text('Selection: Harmony Harp')
    page.get_by_role('group',name='Guardian roles').get_by_role('button',name='Support').tap()
    expect(cards).to_have_count(0);expect(page.locator('.td-guardian-empty')).to_be_visible()
    affordable.tap();expect(cards).to_have_count(14);expect(cards.filter(has_text="Moon Beacon")).to_have_count(1);expect(cards.filter(has_text="Tide Lantern")).to_have_count(1);expect(cards.filter(has_text="Pearl Sentinel")).to_have_count(1)
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
    assert not errors,errors
    b.close()
    print('Budget filter, deterministic price order, explicit purchase and stable hidden selection verified.')
