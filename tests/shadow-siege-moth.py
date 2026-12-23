"""Astral Moth actual Aurora wave and hero-proximity veil marks."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.mothDrawn=false;window.mothMark=false;const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage,f=ctx.fillText;
    ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-enemy-atlas.svg')&&args[1]===1792)window.mothDrawn=true;return d.call(this,img,...args)};
    ctx.fillText=function(text,...args){if(text==='✣')window.mothMark=true;return f.call(this,text,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open codex').tap()
    expect(page.locator('[data-codex-enemy="moth"]')).to_contain_text('30% less normal damage outside 2.4 tiles')
    page.locator('[data-td-map="0"]').tap()
    page.evaluate('()=>{game.td=TowerDefense.create(12,{hero:"ren"});game.td.wave=7;game.td.hero.cell=79;render()}')
    page.get_by_role('button',name='Scout next wave').tap()
    expect(page.locator('#td-wave-intel')).to_contain_text('Astral Moth')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='moth')&&s.elapsed<40)TowerDefense.step(s,.05);s.enemies.find(e=>e.type==='moth').progress=1;}""")
    page.wait_for_function('()=>window.mothDrawn&&window.mothMark')
    assert page.evaluate('()=>TowerDefense.mothVeiled(game.td,game.td.enemies.find(e=>e.type==="moth"))')
    page.evaluate('()=>{game.td.hero.cell=41}')
    assert page.evaluate('()=>!TowerDefense.mothVeiled(game.td,game.td.enemies.find(e=>e.type==="moth"))')
    assert not errors,errors
    b.close()
    print('Astral Moth actual Aurora wave, sprite, veil mark and nearby hero counter verified.')
