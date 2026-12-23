"""Cinder Carapace actual wave, original sprite, heatproof shell and exposed burn."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.cinderDrawn=false;window.cinderMark=false;const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage,f=ctx.fillText;
    ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-enemy-atlas.svg')&&args[1]===1728)window.cinderDrawn=true;return d.call(this,img,...args)};
    ctx.fillText=function(text,...args){if(text==='⬟')window.cinderMark=true;return f.call(this,text,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open codex').tap()
    expect(page.locator('[data-codex-enemy="cinder"]')).to_contain_text('blocks periodic burn damage while shielded')
    page.locator('[data-td-map="0"]').tap()
    page.evaluate('()=>{game.td=TowerDefense.create(7);game.td.wave=7;render()}')
    page.get_by_role('button',name='Scout next wave').tap()
    expect(page.locator('#td-wave-intel')).to_contain_text('Cinder Carapace')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='cinder')&&s.elapsed<40)TowerDefense.step(s,.05);s.enemies.find(e=>e.type==='cinder').progress=1;}""")
    page.wait_for_function('()=>window.cinderDrawn&&window.cinderMark')
    result=page.evaluate("""()=>{const s=game.td,e=s.enemies.find(e=>e.type==='cinder');e.burn=3;e.burnDps=20;const hp=e.hp;
    TowerDefense.step(s,.1);const shielded=e.hp;e.shield=0;TowerDefense.step(s,.1);return [hp,shielded,e.hp]}""")
    assert result[0]==result[1] and result[2]<result[1],result
    assert not errors,errors
    b.close()
    print('Cinder Carapace actual spawn, sprite, heatproof mark and burn after shell break verified.')
