"""Aura placement preview prioritizes new supporters and avoids charging for a preview."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.evaluate('()=>{game.td.gold=650;render()}')
    for kind,cell in [('blade',10),('spirit',12),('frost',1),('sun',0)]:
        page.locator(f'[data-td-type="{kind}"]').tap();page.locator(f'[data-td-cell="{cell}"]').tap()
    before=page.evaluate('()=>({...localStorage})')
    page.locator('[data-td-action="plan"]').tap()
    expect(page.locator('.td-plan-suggestions')).to_contain_text('Most newly boosted guardians first')
    expect(page.locator('[data-td-action="suggestPlacement"]').first).to_contain_text('1 new boosts')
    page.locator('[data-td-cell="11"]').tap()
    expect(page.locator('.td-plan-details')).to_contain_text('1 newly supported')
    expect(page.locator('.td-plan-details')).to_contain_text('2 already boosted')
    assert page.evaluate('()=>({...localStorage})')==before
    assert page.evaluate('game.td.towers.length')==4
    deploy=page.locator('[data-td-action="deployPlan"]')
    deploy.evaluate('el=>el.scrollIntoView({block:"center",behavior:"instant"})')
    assert deploy.bounding_box()['height']>=44
    assert deploy.evaluate('el=>{const r=el.getBoundingClientRect();return el.contains(document.elementFromPoint(r.x+r.width/2,r.y+r.height/2))}')
    deploy.tap()
    assert page.evaluate('game.td.towers.length')==5
    assert page.evaluate('game.td.gold')==90
    assert not errors,errors
    b.close()
    print('Sun Herald aura preview, newly boosted neighbors and explicit purchase verified.')
