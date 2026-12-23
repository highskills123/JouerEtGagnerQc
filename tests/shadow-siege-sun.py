"""Supports nearby guardians with live attack-interval bonus and persisted placement."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.sunDrawn=false;window.sunBoostDrawn=false;
      const ctx=CanvasRenderingContext2D.prototype,draw=ctx.drawImage,fill=ctx.fillText;
      ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-guardian-atlas.svg')&&args[1]===576)window.sunDrawn=true;return draw.call(this,img,...args)};
      ctx.fillText=function(text,...args){if(text==='☀')window.sunBoostDrawn=true;return fill.call(this,text,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-cell="11"]').tap()
    page.locator('[data-td-type="sun"]').tap()
    page.locator('[data-td-cell="10"]').tap()
    expect(page.locator('.td-unit-detail')).to_contain_text('Nearby guardians supported: 1')
    page.wait_for_function('() => window.sunDrawn&&window.sunBoostDrawn')
    page.locator('[data-td-cell="11"]').tap()
    expect(page.locator('.td-unit-detail')).to_contain_text('15% shorter attack interval')
    expect(page.locator('.td-unit-detail')).to_contain_text('0.49 SEC')
    page.locator('[data-td-action="campaign"]').tap()
    page.locator('[data-td-action="resume"]').tap()
    page.locator('[data-td-cell="11"]').tap()
    expect(page.locator('.td-unit-detail')).to_contain_text('0.49 SEC')
    page.locator('[data-td-cell="10"]').tap()
    page.locator('[data-td-action="sell"]').tap()
    page.locator('[data-td-cell="11"]').tap()
    expect(page.locator('.td-unit-detail')).to_contain_text('0.58 SEC')
    assert not errors,errors
    b.close()
    print('Sun Herald actual sprite, aura and shorter attack interval, persisted formation and sale verified.')
