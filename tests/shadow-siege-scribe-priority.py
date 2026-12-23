"""Scribes targeting only where relevant and preserves actual priority on resume."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-cell="11"]').tap();expect(page.locator('[data-td-target="nullscribe"]')).to_have_count(0)
    page.evaluate('()=>{game.td=TowerDefense.create(14);render()}')
    page.locator('[data-td-cell="13"]').tap();btn=page.get_by_role('button',name='Scribes')
    expect(btn).to_be_visible();assert btn.bounding_box()['height']>=44
    btn.tap();expect(btn).to_be_focused();expect(btn).to_have_attribute('aria-pressed','true')
    page.locator('[data-td-action="campaign"]').tap();page.locator('[data-td-action="resume"]').tap();page.locator('[data-td-cell="13"]').tap()
    expect(btn).to_have_attribute('aria-pressed','true')
    page.locator('[data-td-action="wave"]').tap()
    result=page.evaluate("""()=>{const s=game.td,t=TowerDefense.towerAt(s,13);s.spawnQueue=[];const a={id:70,type:'scout',progress:2.2,hp:500,maxHp:500},b={id:71,type:'nullscribe',progress:1.65,hp:500,maxHp:500};s.enemies=[a,b];t.cooldown=0;TowerDefense.step(s,.05);const prioritized=a.hp===500&&b.hp<500;b.hp=0;t.cooldown=0;TowerDefense.step(s,.05);return [prioritized,a.hp<500]}""")
    assert result==[True,True],result
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
    assert not errors,errors
    b.close()
    print('Scribes priority visibility, accessible control, checkpoint and true targeting/fallback verified.')
