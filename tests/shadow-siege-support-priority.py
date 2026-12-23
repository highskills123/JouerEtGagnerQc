"""Support target priority actual attack, live preview, and persistence on mobile."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap();page.locator('[data-td-cell="11"]').tap()
    btn=page.get_by_role('button',name='Support foes');btn.tap();expect(btn).to_have_attribute('aria-pressed','true')
    expect(page.locator('#td-target-explanation')).to_contain_text('heal, protect, cleanse')
    page.reload();page.locator('[data-game="tower"]').tap();page.locator('[data-td-action="resume"]').tap();page.locator('[data-td-cell="11"]').tap();expect(btn).to_have_attribute('aria-pressed','true')
    page.locator('[data-td-action="wave"]').tap()
    assert page.evaluate("""()=>{const s=game.td;s.spawnQueue=['scout'];s.spawnTimer=99;s.enemies=[{id:1,type:'scout',hp:900,maxHp:900,progress:2,freeze:50},{id:2,type:'purifier',hp:900,maxHp:900,progress:.3,freeze:50}];const t=TowerDefense.towerAt(s,11);const picked=TowerDefense.guardianTargetPreview(s,t).type;TowerDefense.step(s,.025);s.paused=true;return picked==='purifier'&&s.enemies[0].hp===900&&s.enemies[1].hp<900}""")
    assert not errors,errors
    b.close()
    print('Real support-priority shot, preview and checkpoint verified.')
