"""Actual later campaign enemy with readable live guardian cooldown disruption."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.binderDrawn=false;window.bindMark=false;
    const ctx=CanvasRenderingContext2D.prototype,draw=ctx.drawImage,fill=ctx.fillText;
    ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-enemy-atlas.svg')&&args[1]===1472)window.binderDrawn=true;return draw.call(this,img,...args)};
    ctx.fillText=function(text,...args){if(text==='☍')window.bindMark=true;return fill.call(this,text,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open codex').tap()
    expect(page.locator('[data-codex-enemy="binder"]')).to_contain_text('25%')
    page.locator('[data-td-map="0"]').tap()
    page.evaluate("""()=>{game.td=TowerDefense.create(9);game.td.wave=7;render()}""")
    page.locator('[data-td-cell="31"]').tap()
    page.get_by_role('button',name='Scout next wave').tap()
    expect(page.locator('#td-wave-intel')).to_contain_text('Dusk Binder')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='binder')&&s.elapsed<40)TowerDefense.step(s,.05);const e=s.enemies.find(e=>e.type==='binder');e.progress=1;TowerDefense.towerAt(s,31).cooldown=99;}""")
    expect(page.locator('#td-bind-status')).to_be_visible()
    expect(page.locator('#td-selected-interval')).to_have_text(page.evaluate("(TowerDefense.TOWERS.blade.interval*1.25).toFixed(2)+' SEC'"))
    page.wait_for_function('()=>window.binderDrawn&&window.bindMark')
    page.evaluate("""()=>{const e=game.td.enemies.find(e=>e.type==='binder');e.freeze=3;window.bindMark=false;}""")
    expect(page.locator('#td-bind-status')).to_be_hidden()
    expect(page.locator('#td-selected-interval')).to_have_text('0.58 SEC')
    assert not errors,errors
    b.close()
    print('Dusk Binder actual wave, original sprite, live disruption and freeze counter verified.')
