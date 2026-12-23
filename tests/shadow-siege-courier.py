"""Scout the late-realm Mist Courier, draw its sprite and verify its death pulse."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.courierDrawn=false;window.hasteMark=false;
    const ctx=CanvasRenderingContext2D.prototype,draw=ctx.drawImage,fill=ctx.fillText;
    ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-enemy-atlas.svg')&&args[1]===1536)window.courierDrawn=true;return draw.call(this,img,...args)};
    ctx.fillText=function(text,...args){if(text==='➶')window.hasteMark=true;return fill.call(this,text,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open codex').tap()
    expect(page.locator('[data-codex-enemy="courier"]')).to_contain_text('25% faster')
    page.locator('[data-td-map="0"]').tap()
    page.evaluate('()=>{game.td=TowerDefense.create(10);game.td.wave=6;render()}')
    page.get_by_role('button',name='Scout next wave').tap()
    expect(page.locator('#td-wave-intel')).to_contain_text('Mist Courier')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate('()=>{const s=game.td;while(!s.enemies.some(e=>e.type==="courier")&&s.elapsed<30)TowerDefense.step(s,.05);s.enemies.find(e=>e.type==="courier").progress=1;}')
    page.wait_for_function('() => window.courierDrawn')
    result=page.evaluate("""()=>{const s=game.td,c=s.enemies.find(e=>e.type==='courier'),a=s.enemies.find(e=>e.type==='scout');a.progress=c.progress+.1;c.hp=0;TowerDefense.step(s,.05);return a.courierHaste;}""")
    assert result>2
    page.wait_for_function('() => window.hasteMark')
    assert not errors,errors
    b.close()
    print('Mist Courier actual campaign wave, original sprite, haste pulse and tactical/scout marks verified.')
