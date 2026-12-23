"""Actual Lattice Sentinel spawn, original sprite and formation guard."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""(()=>{const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage,f=ctx.fillText;
    ctx.drawImage=function(img,...args){if(img?.src?.endsWith('/td-enemy-atlas.svg')&&args[1]===2624)window.latticeDrawn=true;return d.call(this,img,...args)};
    ctx.fillText=function(t,...args){if(t==='⬢')window.latticeMark=true;return f.call(this,t,...args)};})()""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open codex').tap();expect(page.locator('[data-codex-enemy="lattice"]')).to_contain_text('25% less')
    page.locator('[data-td-map="0"]').tap();page.evaluate('()=>{game.td=TowerDefense.create(14);game.td.wave=6;render()}')
    page.get_by_role('button',name='Scout next wave').tap();expect(page.locator('#td-wave-intel')).to_contain_text('Lattice Sentinel gains')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='lattice')&&s.elapsed<60)TowerDefense.step(s,.05);let e=s.enemies.find(e=>e.type==='lattice'),a=s.enemies.find(a=>a!==e&&!TowerDefense.isBoss(a.type));e.progress=3;a.progress=3.2;}""")
    page.wait_for_function('()=>window.latticeDrawn&&window.latticeMark')
    assert page.evaluate('()=>TowerDefense.latticeGuarded(game.td,game.td.enemies.find(e=>e.type==="lattice"))')
    page.evaluate('()=>{game.td.enemies.find(e=>e.type==="lattice").freeze=2}')
    assert not page.evaluate('()=>TowerDefense.latticeGuarded(game.td,game.td.enemies.find(e=>e.type==="lattice"))')
    assert not errors,errors
    b.close()
    print('Lattice Sentinel actual spawn, original atlas, live protection and freeze counter verified.')
