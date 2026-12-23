"""A late campaign foe with renewable shields, original sprite and tactical counter."""
import os
from playwright.sync_api import expect, sync_playwright
with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=browser.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[]
    page.on('pageerror',lambda error:errors.append(str(error)))
    page.add_init_script("""window.scarabDrawn=false;window.rechargeDrawn=false;
      const ctx=CanvasRenderingContext2D.prototype,draw=ctx.drawImage,fill=ctx.fillText;
      ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-enemy-atlas.svg')&&args[1]===1280)window.scarabDrawn=true;return draw.call(this,img,...args)};
      ctx.fillText=function(text,...args){if(text==='↻')window.rechargeDrawn=true;return fill.call(this,text,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    page.locator('[data-game="tower"]').tap()
    page.get_by_role('button',name='Open codex').tap()
    expect(page.locator('[data-codex-enemy="scarab"]')).to_contain_text('2.5 seconds without damage')
    page.locator('[data-td-map="0"]').tap()
    page.evaluate("""() => {game.td=TowerDefense.create(8);game.td.wave=6;render()}""")
    page.get_by_role('button',name='Scout next wave').tap()
    expect(page.locator('#td-wave-intel')).to_contain_text('1 × Jade Scarab')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""() => {
      const s=game.td;
      while(!s.enemies.some(e=>e.type==='scarab')&&s.elapsed<20)TowerDefense.step(s,.05);
      const e=s.enemies.find(e=>e.type==='scarab');e.shield=0;e.shellDelay=0;
    }""")
    page.wait_for_function('() => window.scarabDrawn&&window.rechargeDrawn')
    page.evaluate("""() => {const e=game.td.enemies.find(e=>e.type==='scarab');e.burn=3;e.burnDps=2;window.rechargeDrawn=false}""")
    page.wait_for_timeout(300)
    assert not page.evaluate('window.rechargeDrawn')
    assert not errors,errors
    browser.close()
    print('Jade Scarab actual wave, original sprite, rechargeable shield mark and burning counter verified.')
