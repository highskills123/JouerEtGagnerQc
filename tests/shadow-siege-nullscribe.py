"""Null Scribe real spawn, sprite, mark cleanse and frozen cancellation."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.nullDrawn=false;window.nullMark=false;const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage,f=ctx.fillText;
    ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-enemy-atlas.svg')&&args[1]===2560)window.nullDrawn=true;return d.call(this,img,...args)};
    ctx.fillText=function(t,...args){if(t==='⊗')window.nullMark=true;return f.call(this,t,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open codex').tap();expect(page.locator('[data-codex-enemy="nullscribe"]')).to_contain_text('Moon Etcher');expect(page.locator('[data-codex-enemy="nullscribe"]')).to_contain_text('Freezing pauses its pulse')
    page.locator('[data-td-map="0"]').tap();page.evaluate('()=>{game.td=TowerDefense.create(14);game.td.wave=8;render()}')
    page.get_by_role('button',name='Scout next wave').tap();expect(page.locator('#td-wave-intel')).to_contain_text('Null Scribe cleanses')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='nullscribe')&&s.elapsed<80)TowerDefense.step(s,.05);const n=s.enemies.find(e=>e.type==='nullscribe');n.progress=4;s.enemies=[n]}""")
    page.wait_for_function('()=>window.nullDrawn')
    result=page.evaluate("""()=>{const s=game.td,n=s.enemies[0],a={id:99,type:'scout',progress:4.2,hp:500,maxHp:500,stormMark:3,harpTime:3,scribeTime:3,etcherTime:3,slow:2};s.enemies.push(a);n.nullCooldown=.01;TowerDefense.step(s,.05);const cleared=a.stormMark===0&&a.harpTime===0&&a.scribeTime===0&&a.etcherTime===0&&a.slow>0;a.stormMark=3;a.etcherTime=3;n.freeze=1;n.nullCooldown=.01;TowerDefense.step(s,.05);return [cleared,a.stormMark>0&&a.etcherTime>0]}""")
    assert result==[True,True],result
    page.wait_for_function('()=>window.nullMark')
    assert not errors,errors
    b.close()
    print('Null Scribe real wave, original atlas, actual cleanse pulse and frozen prevention verified.')
