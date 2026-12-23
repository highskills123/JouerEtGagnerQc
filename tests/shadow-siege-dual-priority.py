"""Dual status priority selects and damages the actual eligible foe, preserves checkpoint."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-type="twilight"]').tap();page.locator('[data-td-cell="11"]').tap()
    btn=page.locator('[data-td-target="twilight"]');btn.tap();expect(btn).to_be_focused();expect(btn).to_have_attribute('aria-pressed','true')
    page.reload();page.locator('[data-game="tower"]').tap();page.locator('[data-td-action="resume"]').tap();page.locator('[data-td-cell="11"]').tap()
    expect(btn).to_have_attribute('aria-pressed','true')
    page.locator('[data-td-action="wave"]').tap()
    result=page.evaluate("""()=>{const s=game.td,TD=TowerDefense,t=TD.towerAt(s,11);s.hero.cooldown=99;s.spawnQueue=[];const a={id:96,type:'scout',progress:1.8,hp:500,maxHp:500,burn:2,burnDps:0},b={id:97,type:'shield',progress:1.5,hp:500,maxHp:500,burn:2,burnDps:0,slow:2};s.enemies=[a,b];t.cooldown=0;const first=TD.guardianTargetPreview(s,t).type;TD.step(s,.05);b.slow=0;t.cooldown=0;const next=TD.guardianTargetPreview(s,t).type;TD.step(s,.05);s.paused=true;return [first,next,a.hp,b.hp]}""")
    assert result==['shield','scout',470,446],result
    assert not errors,errors
    b.close()
    print('Dual status priority selects combined burn/chill, falls back to First, and restores formation.')
