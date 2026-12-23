"""Mist Regent spawns in the final realm; actual veil pose, counter and boss HUD."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.regentDrawn=false;window.veilDrawn=false;const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage;
    ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-enemy-atlas.svg')){if(args[1]===1600)window.regentDrawn=true;if(args[1]===1664)window.veilDrawn=true;}return d.call(this,img,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open codex').tap()
    expect(page.locator('[data-codex-enemy="regent"]')).to_contain_text('20% of max HP')
    page.locator('[data-td-map="0"]').tap()
    page.evaluate('()=>{game.td=TowerDefense.create(11);game.td.wave=9;render()}')
    page.get_by_role('button',name='Scout next wave').tap()
    expect(page.locator('#td-wave-intel')).to_contain_text('Mist Regent')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='regent')&&s.elapsed<40)TowerDefense.step(s,.05);s.enemies.find(e=>e.type==='regent').progress=1;}""")
    expect(page.locator('#td-boss-name')).to_have_text('MIST REGENT')
    page.wait_for_function('()=>window.regentDrawn')
    page.evaluate("""()=>{const s=game.td,e=s.enemies.find(e=>e.type==='regent');e.hp=e.maxHp*.64;TowerDefense.step(s,.05);}""")
    expect(page.locator('#td-eclipse-alert')).to_have_text('Mist veil · Slow or freeze!')
    expect(page.locator('#td-boss-phase')).to_have_text('Veil charging')
    page.wait_for_function('()=>window.veilDrawn')
    page.evaluate("""()=>{const s=game.td,e=s.enemies.find(e=>e.type==='regent');e.freeze=3;TowerDefense.step(s,.05);}""")
    expect(page.locator('#td-boss-phase')).to_have_text('Veil dispersed')
    expect(page.locator('#td-eclipse-alert')).to_be_hidden()
    assert not errors,errors
    b.close()
    print('Mist Regent actual final realm spawn, two sprite rows, accessible veil cue and freeze interrupt verified.')
