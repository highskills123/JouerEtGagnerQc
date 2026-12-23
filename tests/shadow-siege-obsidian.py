"""Obsidian Needle original sprite, actual purchase, shield repair protection and restore."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""(()=>{const c=CanvasRenderingContext2D.prototype,d=c.drawImage;c.drawImage=function(img,...args){if(img?.src?.endsWith('/td-guardian-atlas.svg')&&args[1]===1344)window.needleDrawn=true;return d.call(this,img,...args)}})()""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open guardian codex').tap()
    expect(page.locator('[data-codex-guardian="obsidian"]')).to_contain_text('shield regeneration are blocked')
    page.locator('[data-td-map="0"]').tap();page.locator('[data-td-type="obsidian"]').tap();page.locator('[data-td-cell="11"]').tap()
    expect(page.locator('#td-gold')).to_have_text('100')
    page.wait_for_function('()=>window.needleDrawn')
    page.locator('[data-td-action="campaign"]').tap();page.locator('[data-td-action="resume"]').tap()
    assert page.evaluate('()=>TowerDefense.towerAt(game.td,11).type==="obsidian"')
    page.locator('[data-td-action="wave"]').tap()
    result=page.evaluate("""()=>{const s=game.td,TD=TowerDefense,t=TD.towerAt(s,11);s.hero.cooldown=99;s.spawnQueue=[];const a={id:70,type:'scarab',hp:500,maxHp:500,shield:30,maxShield:100,progress:1.5};const m={id:71,type:'glassmender',hp:500,maxHp:500,progress:1.2,glassCooldown:.01};s.enemies=[a,m];t.cooldown=0;TD.step(s,.05);s.paused=true;game.tdCell=11;render();return [a.shield,TD.repairBlocked(a)]}""")
    assert result==[11,True],result
    expect(page.locator('#td-live-conditions')).to_contain_text('Shield repair blocked')
    assert not errors,errors
    b.close()
    print('Obsidian Needle original sprite, explicit purchase, checkpoint and repair block verified.')
