"""Tide Lantern placement preview, exact radius and no spending until explicit deployment."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.evaluate('()=>{game.td.gold=650;render()}')
    page.locator('[data-td-action="moveHero"]').tap();page.locator('[data-td-cell="21"]').tap()
    page.locator('[data-td-type="tidelantern"]').tap()
    before=page.evaluate('()=>({...localStorage})');gold=page.evaluate('game.td.gold')
    page.locator('[data-td-action="plan"]').tap()
    expect(page.locator('.td-plan-suggestions')).to_contain_text('New Undertow protection first')
    expect(page.locator('[data-td-action="suggestPlacement"]').first).to_contain_text('New protection')
    page.locator('[data-td-cell="79"]').tap();expect(page.locator('.td-plan-details')).to_contain_text('Hero outside protection')
    page.locator('[data-td-cell="11"]').tap();expect(page.locator('.td-plan-details')).to_contain_text('Hero gains Undertow protection')
    expect(page.locator('.td-plan-details')).to_contain_text('1.80 protection radius')
    assert page.evaluate('()=>({...localStorage})')==before and page.evaluate('game.td.gold')==gold
    page.locator('[data-td-action="deployPlan"]').tap()
    assert page.evaluate('game.td.gold')==gold-145
    page.locator('[data-td-action="plan"]').tap();page.locator('[data-td-cell="12"]').tap()
    expect(page.locator('.td-plan-details')).to_contain_text('Hero already protected · no stacking')
    assert not errors,errors
    b.close()
    print('Tide Lantern real placement radius, new protection ranking, explicit purchase and overlap verified.')
