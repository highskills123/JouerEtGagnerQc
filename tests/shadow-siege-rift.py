"""Rift Hammer touch purchase, original battle atlas and shield-break knockback."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.riftDrawn=false;const d=CanvasRenderingContext2D.prototype.drawImage;CanvasRenderingContext2D.prototype.drawImage=function(img,...args){if(img.src?.endsWith('/td-guardian-atlas.svg')&&args[1]===896)window.riftDrawn=true;return d.call(this,img,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.get_by_role('group',name='Guardian roles').get_by_role('button',name='Control').tap()
    page.locator('[data-td-type="rift"]').tap();page.locator('[data-td-cell="11"]').tap()
    expect(page.locator('.td-unit-detail')).to_contain_text('Rift Hammer')
    page.wait_for_function('()=>window.riftDrawn')
    page.locator('[data-td-action="wave"]').tap()
    result=page.evaluate("""()=>{const s=game.td,t=TowerDefense.towerAt(s,11);s.hero.cooldown=999;s.spawnQueue=[];const e={id:999,type:'anchor',progress:1.4,hp:500,maxHp:500,shield:150,maxShield:150};s.enemies=[e];t.cooldown=0;TowerDefense.step(s,.05);const partial=e.shield>0&&!e.pushGuard;const before=e.progress;t.cooldown=0;TowerDefense.step(s,.05);return [partial,e.shield===0,e.progress<before-1,!!e.pushGuard];}""")
    assert result==[True]*4,result
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
    assert not errors,errors
    b.close()
    print('Rift Hammer touch purchase, original atlas and actual shield-break knockback verified.')
