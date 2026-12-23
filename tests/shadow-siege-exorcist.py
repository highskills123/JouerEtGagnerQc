"""Seal Monk actual purchase, portrait, suppression of Null Scribe and resumed pulse."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.sealMonkDrawn=false;const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage;
    ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-guardian-atlas.svg')&&args[1]===1152)window.sealMonkDrawn=true;return d.call(this,img,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-type="exorcist"]').tap();page.locator('[data-td-cell="11"]').tap()
    expect(page.locator('.td-unit-detail')).to_contain_text('Seal Monk');page.wait_for_function('()=>window.sealMonkDrawn')
    page.locator('[data-td-action="wave"]').tap()
    result=page.evaluate("""()=>{const s=game.td,t=TowerDefense.towerAt(s,11);s.hero.cooldown=999;s.spawnQueue=[];const e={id:70,type:'nullscribe',progress:1.5,hp:500,maxHp:500,nullCooldown:.01},a={id:71,type:'scout',progress:1.2,hp:500,maxHp:500,harpTime:3};s.enemies=[e,a];t.cooldown=0;TowerDefense.step(s,.05);const muted=TowerDefense.sealMuted(e)&&a.harpTime>0;e.sealMuted=0;t.cooldown=99;TowerDefense.step(s,.05);return [muted,a.harpTime===0]}""")
    assert result==[True,True],result
    assert not errors,errors
    b.close()
    print('Seal Monk portrait, actual inflicted silence, suppressed cleanse and resumed support verified.')
