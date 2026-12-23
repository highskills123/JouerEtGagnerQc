"""Real wave counter recommendations open the planning preview without spending."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.evaluate("()=>{game.td=TowerDefense.create(13,{hero:'sora'});game.td.wave=7;render()}")
    page.get_by_role('button',name='Scout next wave').tap()
    region=page.get_by_role('region',name='Suggested guardians')
    expect(region.get_by_role('button')).to_have_count(3)
    rift=region.locator('[data-td-scout-type="rift"]');expect(rift).to_contain_text('165 gold')
    before=page.evaluate("localStorage.getItem('play-earn-td-save-v1')")
    rift.tap();expect(page.locator('[data-td-action="plan"]')).to_be_focused()
    assert page.evaluate('()=>game.tdType==="rift"&&game.tdMode==="plan"&&game.td.towers.length===0')
    page.locator('[data-td-cell="23"]').tap()
    expect(page.locator('.td-plan-details')).to_contain_text('Rift Hammer')
    expect(page.locator('#td-gold')).to_have_text('720')
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==before
    page.locator('[data-td-action="deployPlan"]').tap();expect(page.locator('#td-gold')).to_have_text('555')
    assert page.evaluate('()=>game.td.towers[0].type==="rift"')
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
    assert not errors,errors
    b.close()
    print('Real wave counter suggestions, focus, no-cost preview and explicit deployment verified.')
