"""Quill purchase, original sprite, and one normal hero hit boosted by its mark."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.quillDrawn=false;const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage;
    ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-guardian-atlas.svg')&&args[1]===1088)window.quillDrawn=true;return d.call(this,img,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-action="moveHero"]').tap();page.locator('[data-td-cell="22"]').tap()
    page.get_by_role('group',name='Guardian roles').get_by_role('button',name='Support').tap()
    page.locator('[data-td-type="quill"]').tap();page.locator('[data-td-cell="11"]').tap()
    expect(page.locator('.td-unit-detail')).to_contain_text('Runic Quill');page.wait_for_function('()=>window.quillDrawn')
    page.locator('[data-td-action="wave"]').tap()
    result=page.evaluate("""()=>{const s=game.td,h=s.hero,t=TowerDefense.towerAt(s,11),e={id:70,type:'scout',hp:500,maxHp:500,progress:1.5};s.spawnQueue=[];s.enemies=[e];h.cooldown=999;t.cooldown=0;TowerDefense.step(s,.05);const first=e.hp,marked=TowerDefense.scribeMarked(e);t.cooldown=99;h.cooldown=0;TowerDefense.step(s,.05);const second=e.hp,consumed=!TowerDefense.scribeMarked(e);h.cooldown=0;TowerDefense.step(s,.05);return [first,marked,second,consumed,second-e.hp]}""")
    assert result[0]==482 and result[1] and abs(result[2]-437.2)<.001 and result[3] and abs(result[4]-32)<.001,result
    assert not errors,errors
    b.close()
    print('Runic Quill actual portrait, deployment, normal hero-hit bonus and mark consumption verified.')
