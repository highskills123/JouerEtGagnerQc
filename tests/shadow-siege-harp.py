"""Harmony Harp real purchase, mark and one-time boost from a different guardian."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.harpDrawn=false;const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage;
    ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-guardian-atlas.svg')&&args[1]===960)window.harpDrawn=true;return d.call(this,img,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.get_by_role('group',name='Guardian roles').get_by_role('button',name='Support').tap()
    page.locator('[data-td-type="harp"]').tap();page.locator('[data-td-cell="11"]').tap()
    expect(page.locator('.td-unit-detail')).to_contain_text('Harmony Harp')
    page.wait_for_function('()=>window.harpDrawn')
    page.get_by_role('group',name='Guardian roles').get_by_role('button',name='Damage').tap()
    page.locator('[data-td-type="blade"]').tap();page.locator('[data-td-cell="12"]').tap()
    page.locator('[data-td-action="wave"]').tap()
    result=page.evaluate("""()=>{const s=game.td,a=TowerDefense.towerAt(s,11),b=TowerDefense.towerAt(s,12);s.hero.cooldown=999;s.spawnQueue=[];const e={id:98,type:'scout',progress:1.7,hp:500,maxHp:500};s.enemies=[e];b.cooldown=99;a.cooldown=0;TowerDefense.step(s,.05);const marked=TowerDefense.harpMarked(e)&&e.hp===480;a.cooldown=0;TowerDefense.step(s,.05);const same=e.hp===460&&TowerDefense.harpMarked(e);a.cooldown=99;b.cooldown=0;TowerDefense.step(s,.05);return [marked,same,Math.abs(e.hp-432.7)<.001,!TowerDefense.harpMarked(e)]}""")
    assert result==[True]*4,result
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
    assert not errors,errors
    b.close()
    print('Harmony Harp original atlas, actual marked attacks and one-time different-guardian bonus verified.')
