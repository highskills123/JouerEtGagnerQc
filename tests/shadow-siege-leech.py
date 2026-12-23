"""Rune Leech wave, original sheet, live hero status and freeze counter."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.leechDrawn=false;window.leechMark=false;const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage,f=ctx.fillText;
    ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-enemy-atlas.svg')&&args[1]===1984)window.leechDrawn=true;return d.call(this,img,...args)};
    ctx.fillText=function(text,...args){if(text==='⌁')window.leechMark=true;return f.call(this,text,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open codex').tap()
    expect(page.locator('[data-codex-enemy="leech"]')).to_contain_text('40% within 1.6 tiles')
    page.locator('[data-td-map="0"]').tap()
    page.evaluate('()=>{game.td=TowerDefense.create(12,{hero:"ren"});game.td.wave=8;game.td.hero.cell=79;render()}')
    page.get_by_role('button',name='Scout next wave').tap()
    expect(page.locator('#td-wave-intel')).to_contain_text('Rune Leech')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='leech')&&s.elapsed<40)TowerDefense.step(s,.05);s.enemies.find(e=>e.type==='leech').progress=1;s.hero.cell=41;}""")
    page.wait_for_function('()=>window.leechDrawn&&window.leechMark')
    expect(page.locator('#td-hero-leech')).to_be_visible()
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth&&innerWidth===320')
    assert page.evaluate('()=>TowerDefense.heroRecovery(game.td)')==.6
    page.evaluate('()=>game.td.enemies.find(e=>e.type==="leech").freeze=3')
    expect(page.locator('#td-hero-leech')).to_be_hidden()
    assert page.evaluate('()=>TowerDefense.heroRecovery(game.td)')==1
    assert not errors,errors
    b.close()
    print('Rune Leech actual Aurora spawn, original sprite, hero recovery status and freeze verified.')
