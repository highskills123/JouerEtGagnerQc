"""Repairable priority selects unmarked ordinary shield capacity, distributes marks, and resumes."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-type="obsidian"]').tap();page.locator('[data-td-cell="11"]').tap()
    btn=page.locator('[data-td-target="repairable"]');btn.tap();expect(btn).to_be_focused();expect(btn).to_have_attribute('aria-pressed','true')
    page.reload();page.locator('[data-game="tower"]').tap();page.locator('[data-td-action="resume"]').tap();page.locator('[data-td-cell="11"]').tap()
    expect(btn).to_have_attribute('aria-pressed','true')
    page.locator('[data-td-action="wave"]').tap()
    result=page.evaluate("""()=>{const s=game.td,TD=TowerDefense,t=TD.towerAt(s,11);s.hero.cooldown=99;s.spawnQueue=[];const a={id:70,type:'scout',progress:1.8,hp:500,maxHp:500},b={id:71,type:'shield',progress:1.6,hp:500,maxHp:500,shield:0,maxShield:100},c={id:72,type:'scarab',progress:1.4,hp:500,maxHp:500,shield:0,maxShield:100};s.enemies=[a,b,c];t.cooldown=0;TD.step(s,.05);const next=TD.guardianTargetPreview(s,t).type;t.cooldown=0;TD.step(s,.05);s.paused=true;return [a.hp,TD.repairBlocked(b),TD.repairBlocked(c),next]}""")
    assert result==[500,True,True,'scarab'],result
    assert not errors,errors
    b.close()
    print('Repairable priority real distribution, focus and recovered checkpoint verified.')
