"""Tempo Dial actual attack shortens resistance and enables a new Gale Fan push."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.dialDrawn=false;const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage;
    ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-guardian-atlas.svg')&&args[1]===1024)window.dialDrawn=true;return d.call(this,img,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.evaluate('()=>{game.td.gold=1000;render()}')
    page.locator('[data-td-type="gale"]').tap();page.locator('[data-td-cell="11"]').tap()
    page.locator('[data-td-type="dial"]').tap();page.locator('[data-td-cell="12"]').tap()
    expect(page.locator('.td-unit-detail')).to_contain_text('Tempo Dial');page.wait_for_function('()=>window.dialDrawn')
    page.locator('[data-td-action="wave"]').tap()
    result=page.evaluate("""()=>{const s=game.td;s.hero.cooldown=999;s.spawnQueue=[];const gale=TowerDefense.towerAt(s,11),dial=TowerDefense.towerAt(s,12),e={id:99,type:'scout',progress:1.65,hp:500,maxHp:500};s.enemies=[e];gale.cooldown=0;dial.cooldown=99;TowerDefense.step(s,.05);const before=e.pushGuard;gale.cooldown=99;dial.cooldown=0;TowerDefense.step(s,.05);const after=e.pushGuard;dial.cooldown=0;TowerDefense.step(s,.05);dial.cooldown=0;TowerDefense.step(s,.05);const clear=e.pushGuard===0;e.progress=1.65;gale.cooldown=0;dial.cooldown=99;TowerDefense.step(s,.05);return [before,after,clear,e.progress<1.65] }""")
    assert result[0]>2.9 and 1.6<result[1]<1.8 and result[2] and result[3],result
    assert not errors,errors
    b.close()
    print('Tempo Dial original atlas, actual removal of resistance and renewed knockback verified.')
