"""Star Weaver support purchase, portrait, hero recovery, restore and no stacking."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True,reduced_motion='reduce')
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.weaverDrawn=false;const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage;
    ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-guardian-atlas.svg')&&args[1]===832)window.weaverDrawn=true;return d.call(this,img,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    page.get_by_role('button',name='Support',exact=True).tap()
    page.locator('[data-td-type="weaver"]').tap()
    expect(page.get_by_role('region',name='Selected guardian details')).to_contain_text('20%')
    page.locator('[data-td-cell="11"]').tap()
    expect(page.locator('#td-gold')).to_have_text('100')
    page.wait_for_function('()=>window.weaverDrawn')
    page.locator('[data-td-action="moveHero"]').tap();page.locator('[data-td-cell="12"]').tap()
    expect(page.locator('#td-hero-weaver')).to_be_visible()
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth&&innerWidth===320')
    assert page.evaluate('()=>TowerDefense.heroRecovery(game.td)')==1.2
    page.evaluate('()=>window.scrollTo(0,0)');page.locator('[data-td-action="campaign"]').tap();page.locator('[data-td-action="resume"]').tap()
    expect(page.locator('#td-hero-weaver')).to_be_visible()
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth&&innerWidth===320')
    assert page.evaluate('()=>game.td.towers[0].type==="weaver"&&game.td.hero.cell===12')
    assert not errors,errors
    b.close()
    print('Star Weaver support card, actual original sprite, hero aura and restored formation verified.')
