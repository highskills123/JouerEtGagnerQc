"""Gale Fan purchase, checkpoint restore, live push and atlas animation."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=browser.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[]
    page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.galeFrames=[];const ctx=CanvasRenderingContext2D.prototype,draw=ctx.drawImage;
      ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-guardian-atlas.svg')&&args[1]===512)window.galeFrames.push(args[0]);return draw.call(this,img,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    page.locator('[data-game="tower"]').tap()
    page.locator('[data-td-map="0"]').tap()
    card=page.locator('[data-td-type="gale"]')
    expect(card).to_contain_text('120 gold')
    card.tap()
    expect(page.locator('.td-description')).to_contain_text('resists further pushes')
    page.locator('[data-td-cell="11"]').tap()
    page.reload()
    page.get_by_role('button',name='Resume saved battle').tap()
    expect(page.locator('[data-td-cell="11"]')).to_have_accessible_name('Gale Fan, level 1 at 2, 2')
    page.wait_for_function('() => window.galeFrames.includes(0)')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""() => {const s=game.td;s.hero.cooldown=99;s.spawnQueue=[];
       s.enemies=[{id:80,type:'hound',hp:500,maxHp:500,progress:2,slow:0}];
       TowerDefense.step(s,.05);
    }""")
    page.wait_for_function('() => game.td.enemies[0].pushGuard>0 && window.galeFrames.some(x=>x===64||x===128)')
    assert page.evaluate('() => game.td.enemies[0].progress<2')
    assert page.evaluate('() => document.documentElement.scrollWidth===innerWidth')
    assert not errors,errors
    browser.close()
    print('Gale Fan atlas, touch deployment, save restore and live knockback verified.')
