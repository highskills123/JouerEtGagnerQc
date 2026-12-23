"""Linked shield target intercepts real escorted shields then targets the boss."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-type="prism"]').tap();page.locator('[data-td-cell="11"]').tap()
    btn=page.locator('[data-td-target="linked"]');btn.tap();expect(btn).to_be_focused();expect(btn).to_have_attribute('aria-pressed','true')
    page.reload();page.locator('[data-game="tower"]').tap();page.locator('[data-td-action="resume"]').tap();page.locator('[data-td-cell="11"]').tap()
    expect(btn).to_have_attribute('aria-pressed','true')
    page.locator('[data-td-action="wave"]').tap()
    result=page.evaluate("""()=>{const s=game.td,TD=TowerDefense,t=TD.towerAt(s,11);s.hero.cooldown=99;s.spawnQueue=[];const a={id:80,type:'scout',progress:1.8,hp:500,maxHp:500,shield:100,maxShield:100},b={id:81,type:'shield',progress:1.5,hp:500,maxHp:500,shield:20,maxShield:100},boss={id:82,type:'glassharbinger',progress:1.2,hp:600,maxHp:1000,shield:0,maxShield:0,glassCharge:3,glassStage:1,glassLinks:[81]};s.enemies=[a,b,boss];t.cooldown=0;const first=TD.guardianTargetPreview(s,t).type;TD.step(s,.05);const next=TD.guardianTargetPreview(s,t).type;t.cooldown=0;TD.step(s,.05);s.paused=true;return [first,next,a.shield,b.shield,boss.hp<600]}""")
    assert result==['shield','glassharbinger',100,0,True],result
    assert not errors,errors
    b.close()
    print('Linked priority real interception, boss fallback, focus and checkpoint verified.')
