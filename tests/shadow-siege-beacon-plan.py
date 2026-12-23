"""Preview and new reveal coverage suggestions don't spend gold or double-count existing auras."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-type="beacon"]').tap();page.locator('[data-td-action="plan"]').tap()
    expect(page.locator('.td-plan-suggestions')).to_contain_text('Most new reveal tiles first')
    page.locator('[data-td-action="suggestPlacement"]').first.tap()
    expect(page.locator('.td-plan-details')).to_contain_text('1.80 reveal radius')
    expect(page.locator('#td-gold')).to_have_text('245')
    expected=page.evaluate('()=>TowerDefense.deploymentPlan(game.td,"beacon",game.tdCell).newRevealTiles.length')
    assert expected>0
    expect(page.locator('.td-plan-details')).to_contain_text(f'{expected} newly revealed path tiles')
    page.locator('[data-td-action="deployPlan"]').tap();expect(page.locator('#td-gold')).to_have_text('95')
    page.locator('[data-td-action="plan"]').tap();page.locator('[data-td-action="suggestPlacement"]').first.tap()
    next_=page.evaluate('()=>TowerDefense.deploymentPlan(game.td,"beacon",game.tdCell).newRevealTiles.length')
    assert next_>0;expect(page.locator('.td-plan-details')).to_contain_text(f'{next_} newly revealed path tiles')
    expect(page.locator('#td-gold')).to_have_text('95')
    assert not errors,errors
    b.close()
    print('Moon Beacon true reveal radius, non-overlapping suggestions and free preview verified.')
