"""Pearl protection circle, new and overlapping guardian recommendations, no implicit purchase."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.evaluate('()=>{game.td.gold=900;render()}')
    for t,c in [('spirit',11),('frost',12),('sun',14)]:page.locator(f'[data-td-type="{t}"]').tap();page.locator(f'[data-td-cell="{c}"]').tap()
    page.locator('[data-td-type="pearl"]').tap();before=page.evaluate('()=>({...localStorage})');gold=page.evaluate('game.td.gold')
    page.locator('[data-td-action="plan"]').tap();expect(page.locator('.td-plan-suggestions')).to_contain_text('Most new Siren protection first')
    expect(page.locator('[data-td-action="suggestPlacement"]').first).to_contain_text('2 new range wards')
    page.locator('[data-td-cell="1"]').tap();expect(page.locator('.td-plan-details')).to_contain_text('2 newly range protected · 0 already protected · 1.80 protection radius')
    assert page.evaluate('()=>({...localStorage})')==before and page.evaluate('game.td.gold')==gold
    page.locator('[data-td-action="deployPlan"]').tap();assert page.evaluate('game.td.gold')==gold-150
    page.locator('[data-td-action="plan"]').tap();page.locator('[data-td-cell="2"]').tap()
    expect(page.locator('.td-plan-details')).to_contain_text('2 already protected')
    assert not errors,errors
    b.close()
    print('Pearl protection placement, new and overlapping guardian counts, explicit deployment verified.')
