"""Binder targeting appears when relevant, prioritizes foes and survives resume."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-cell="11"]').tap()
    expect(page.locator('[data-td-target="binder"]')).to_have_count(0)
    page.evaluate("""()=>{game.td=TowerDefense.create(9);render()}""")
    page.locator('[data-td-cell="31"]').tap()
    btn=page.get_by_role('button',name='Binders')
    expect(btn).to_be_visible()
    assert btn.bounding_box()['height']>=44
    btn.tap();expect(btn).to_have_attribute('aria-pressed','true')
    expect(page.locator('#td-target-explanation')).to_contain_text('Attack Dusk Binders')
    page.locator('[data-td-action="campaign"]').tap()
    page.locator('[data-td-action="resume"]').tap()
    page.locator('[data-td-cell="31"]').tap()
    expect(btn).to_have_attribute('aria-pressed','true')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;s.spawnQueue=[];s.enemies=[{id:70,type:'scout',hp:500,maxHp:500,progress:1.8},{id:71,type:'binder',hp:500,maxHp:500,progress:1}];TowerDefense.step(s,.05);s.paused=true}""")
    assert page.evaluate('()=>game.td.enemies[0].hp===500&&game.td.enemies[1].hp<500')
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
    assert not errors,errors
    b.close()
    print('Binder priority mobile control, resumed checkpoint and actual target selection verified.')
