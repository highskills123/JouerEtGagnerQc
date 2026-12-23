"""Warder preview ranks new protection, identifies overlap, and never spends until deployment."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.evaluate('()=>{game.td.gold=650;render()}')
    for kind,cell in [('blade',10),('spirit',12),('frost',1),('warder',0)]:
        page.locator(f'[data-td-type="{kind}"]').tap();page.locator(f'[data-td-cell="{cell}"]').tap()
    before=page.evaluate('()=>({...localStorage})');gold=page.evaluate('game.td.gold')
    page.locator('[data-td-action="plan"]').tap()
    expect(page.locator('.td-plan-suggestions')).to_contain_text('Most newly protected guardians first')
    expect(page.locator('[data-td-action="suggestPlacement"]').first).to_contain_text('2 new wards')
    page.locator('[data-td-cell="11"]').tap()
    expect(page.locator('.td-plan-details')).to_contain_text('2 newly protected');expect(page.locator('.td-plan-details')).to_contain_text('2 already protected')
    assert page.evaluate('()=>({...localStorage})')==before
    assert page.evaluate('game.td.gold')==gold
    page.locator('[data-td-action="deployPlan"]').tap()
    assert page.evaluate('()=>game.td.towers.length===5&&TowerDefense.warderSource(game.td,TowerDefense.towerAt(game.td,12))!==null')
    assert page.evaluate('game.td.gold')==gold-150
    assert not errors,errors
    b.close()
    print('Briar Warder new-vs-existing preview, ranking, explicit deployment and no preview cost verified.')
