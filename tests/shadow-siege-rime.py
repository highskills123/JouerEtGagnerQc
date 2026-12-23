"""Actual Rime Shell spawn, cold armor, original sprites and counter guide."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""(()=>{const c=CanvasRenderingContext2D.prototype,d=c.drawImage,f=c.fillText;c.drawImage=function(img,...args){if(img?.src?.endsWith('/td-enemy-atlas.svg')&&args[1]===2816)window.rimeDrawn=true;return d.call(this,img,...args)};c.fillText=function(t,...args){if(t==='❄')window.rimeMark=true;return f.call(this,t,...args)}})()""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open codex').tap()
    expect(page.locator('[data-codex-enemy="rime"]')).to_contain_text('35% less')
    page.locator('[data-td-action="survival"]').tap()
    page.evaluate("()=>{game.td.wave=46;render()}")
    page.get_by_role('button',name='Scout next wave').tap()
    expect(page.locator('#td-wave-intel')).to_contain_text('Burning removes its cold armor')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='rime')&&s.elapsed<60&&s.phase==='wave')TowerDefense.step(s,.05);const e=s.enemies.find(e=>e.type==='rime');e.freeze=2;s.paused=true;render()}""")
    page.wait_for_function('()=>window.rimeDrawn&&window.rimeMark')
    assert page.evaluate('()=>TowerDefense.rimeGuarded(game.td.enemies.find(e=>e.type==="rime"))')
    page.evaluate('()=>{game.td.enemies.find(e=>e.type==="rime").burn=2}')
    assert not page.evaluate('()=>TowerDefense.rimeGuarded(game.td.enemies.find(e=>e.type==="rime"))')
    assert not errors,errors
    b.close()
    print('Actual Rime Shell survival spawn, original sprite, cold armor and burn counter verified.')
