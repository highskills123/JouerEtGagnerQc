"""Burning priority is specific to Cinder Duelist, restores and targets a real burning foe."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-type="cinderblade"]').tap();page.locator('[data-td-cell="11"]').tap()
    btn=page.locator('[data-td-target="burning"]');btn.tap();expect(btn).to_be_focused();expect(btn).to_have_attribute('aria-pressed','true')
    page.reload();page.locator('[data-game="tower"]').tap();page.locator('[data-td-action="resume"]').tap();page.locator('[data-td-cell="11"]').tap()
    expect(btn).to_have_attribute('aria-pressed','true')
    page.locator('[data-td-action="wave"]').tap()
    result=page.evaluate("""()=>{const s=game.td,TD=TowerDefense,t=TD.towerAt(s,11);s.hero.cooldown=99;s.spawnQueue=[];
    const a={id:70,type:'scout',progress:1.8,hp:500,maxHp:500},b={id:71,type:'scout',progress:1.5,hp:500,maxHp:500,burn:1,burnDps:0};s.enemies=[a,b];t.cooldown=0;TD.step(s,.05);return [a.hp,b.hp]}""")
    assert result==[500,456.5],result
    assert not errors,errors
    b.close()
    print('Burning priority real target, focus and checkpoint restored.')
