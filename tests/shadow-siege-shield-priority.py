"""Active shields priority, touch controls and formation resume."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-type="rift"]').tap();page.locator('[data-td-cell="11"]').tap()
    group=page.get_by_role('group',name='Target priority')
    shield=group.get_by_role('button',name='Shields',exact=True);shield.tap()
    expect(shield).to_be_focused();expect(shield).to_have_attribute('aria-pressed','true')
    expect(group.locator('.td-target-help')).to_contain_text('active shields')
    assert all(x.bounding_box()['height']>=44 for x in group.get_by_role('button').all())
    page.locator('[data-td-action="campaign"]').tap();page.locator('[data-td-action="resume"]').tap();page.locator('[data-td-cell="11"]').tap()
    expect(shield).to_have_attribute('aria-pressed','true')
    page.locator('[data-td-action="wave"]').tap()
    result=page.evaluate("""()=>{const s=game.td,t=TowerDefense.towerAt(s,11);s.hero.cooldown=999;s.spawnQueue=[];const a={id:1,type:'scout',progress:1.65,hp:500,maxHp:500,shield:0},b={id:2,type:'anchor',progress:1.1,hp:500,maxHp:500,shield:150,maxShield:150};s.enemies=[a,b];t.cooldown=0;TowerDefense.step(s,.05);const first=a.hp===500&&b.shield===69;b.shield=0;t.cooldown=0;TowerDefense.step(s,.05);return [first,a.hp===464,b.hp===500]}""")
    assert result==[True]*3,result
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
    assert not errors,errors
    b.close()
    print('Shields-first touch target, save/resume, actual shield selection and fallback verified.')
