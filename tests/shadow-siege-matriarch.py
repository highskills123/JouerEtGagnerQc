"""New final boss actual spawn, constellation sprite, cue and hero approach."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.matriarchDrawn=false;window.constellationDrawn=false;const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage;
    ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-enemy-atlas.svg')){if(args[1]===1856)window.matriarchDrawn=true;if(args[1]===1920)window.constellationDrawn=true;}return d.call(this,img,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open codex').tap()
    expect(page.locator('[data-codex-enemy="matriarch"]')).to_contain_text('Move the hero within 2.4 tiles')
    page.locator('[data-td-map="0"]').tap()
    page.evaluate('()=>{game.td=TowerDefense.create(12,{hero:"ren"});game.td.wave=21;game.td.hero.cell=79;render()}')
    page.get_by_role('button',name='Scout next wave').tap()
    expect(page.locator('#td-wave-intel')).to_contain_text('Astral Matriarch')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='matriarch')&&s.elapsed<40)TowerDefense.step(s,.05);s.enemies.find(e=>e.type==='matriarch').progress=1;}""")
    expect(page.locator('#td-boss-name')).to_have_text('ASTRAL MATRIARCH')
    page.wait_for_function('()=>window.matriarchDrawn')
    page.evaluate("""()=>{const s=game.td,e=s.enemies.find(e=>e.type==='matriarch');e.hp=e.maxHp*.64;TowerDefense.step(s,.05);}""")
    expect(page.locator('#td-eclipse-alert')).to_have_text('Constellation · Move hero within 2.4 tiles!')
    page.wait_for_function('()=>window.constellationDrawn')
    page.evaluate('()=>{TowerDefense.moveHero(game.td,41);TowerDefense.step(game.td,.05)}')
    expect(page.locator('#td-boss-phase')).to_have_text('Constellation broken')
    expect(page.locator('#td-eclipse-alert')).to_be_hidden()
    assert not errors,errors
    b.close()
    print('Astral Matriarch actual final wave, two sprite rows, accessible constellation cue and hero interrupt verified.')
