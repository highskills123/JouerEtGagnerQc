"""Hourglass Sprite real campaign scout, atlas, wind-up and dash cancellation."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.hourglassDrawn=false;window.hourglassMark=false;const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage,f=ctx.fillText;
    ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-enemy-atlas.svg')&&args[1]===2304)window.hourglassDrawn=true;return d.call(this,img,...args)};
    ctx.fillText=function(t,...args){if(t==='⌛')window.hourglassMark=true;return f.call(this,t,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open codex').tap();expect(page.locator('[data-codex-enemy="hourglass"]')).to_contain_text('65% faster dash')
    page.locator('[data-td-map="0"]').tap()
    page.evaluate("""()=>{game.td=TowerDefense.create(13);game.td.wave=6;render()}""")
    page.get_by_role('button',name='Scout next wave').tap();expect(page.locator('#td-wave-intel')).to_contain_text('Hourglass Sprites')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;while(!s.enemies.some(e=>e.type==='hourglass')&&s.elapsed<70)TowerDefense.step(s,.05);const e=s.enemies.find(e=>e.type==='hourglass');e.progress=3;e.hourCycle=3.3;s.enemies=[e]}""")
    page.wait_for_function('()=>window.hourglassDrawn&&window.hourglassMark')
    result=page.evaluate("""()=>{const s=game.td,e=s.enemies[0];e.hourCycle=3.99;e.hourDash=0;e.slow=0;e.freeze=0;const before=e.progress;TowerDefense.step(s,.05);const dash=TowerDefense.hourglassSurging(e),distance=e.progress-before;e.slow=2;const old=e.progress;TowerDefense.step(s,.05);return [dash,distance,e.progress-old,TowerDefense.hourglassSurging(e)];}""")
    assert result[0] and result[1]>result[2]*2 and not result[3],result
    assert not errors,errors
    b.close()
    print('Hourglass Sprite actual wave, original atlas, wind-up mark, dash and slow cancellation verified.')
