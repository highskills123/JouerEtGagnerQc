"""Star Weaver suggestions, actual aura preview, and no stacking or spending until deploy."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-action="moveHero"]').tap();page.locator('[data-td-cell="11"]').tap()
    page.locator('[data-td-type="weaver"]').tap();page.locator('[data-td-action="plan"]').tap()
    page.locator('[data-td-cell="12"]').tap()
    expect(page.locator('.td-plan-details')).to_contain_text('Hero gains 20% faster skill recovery')
    expect(page.locator('.td-plan-suggestions')).to_contain_text('New hero support first')
    expect(page.locator('#td-gold')).to_have_text('245')
    page.locator('[data-td-action="deployPlan"]').tap()
    expect(page.locator('#td-gold')).to_have_text('100')
    expect(page.locator('#td-hero-weaver')).to_be_visible()
    page.locator('[data-td-action="plan"]').tap();page.locator('[data-td-cell="10"]').tap()
    expect(page.locator('.td-plan-details')).to_contain_text('Hero already supported · no stacking')
    expect(page.locator('#td-gold')).to_have_text('100')
    assert not errors,errors
    b.close()
    print('Star Weaver hero-aware placement, preview, single purchase and redundant aura warning verified.')
