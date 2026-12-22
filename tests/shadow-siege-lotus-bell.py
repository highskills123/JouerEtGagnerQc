"""Test the Lotus Bell through the mobile controls and canvas, including reduced motion."""
import os
import re
from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.environ["CHROMIUM_PATH"])
    page = browser.new_page(viewport={"width":320,"height":720},is_mobile=True,has_touch=True,
                            reduced_motion="reduce")
    errors = []
    page.on("pageerror", lambda error: errors.append(str(error)))
    page.add_init_script("""window.bellIdle=false;window.bellAttack=false;window.bellZone=false;
        const ctx=CanvasRenderingContext2D.prototype, draw=ctx.drawImage, stroke=ctx.stroke;
        ctx.drawImage=function(img,...args){
            if(img.src?.endsWith('/td-guardian-atlas.svg') && args[1]===448){
                if(args[0]===0)window.bellIdle=true;
                else window.bellAttack=true;
            }
            return draw.call(this,img,...args);
        };
        ctx.stroke=function(...args){
            if(this.strokeStyle==='#dcbaff' && this.getLineDash().length===2)window.bellZone=true;
            return stroke.apply(this,args);
        };""")
    page.goto(os.environ["SHADOW_SIEGE_URL"])
    page.locator('nav [data-nav="games"]').tap()
    page.locator('[data-game="tower"]').tap()
    page.locator('[data-td-map="0"]').tap()
    page.get_by_role("button",name=re.compile("Lotus Bell.*135 gold")).tap()
    expect(page.locator(".td-description")).to_contain_text("fixed area")
    site = page.locator('[data-td-cell="11"]')
    site.tap()
    expect(site).to_have_accessible_name(re.compile("Lotus Bell, level 1"))
    expect(page.locator('#td-gold')).to_have_text('110')
    assert page.evaluate("() => document.documentElement.scrollWidth === window.innerWidth")
    page.locator('[data-td-action="campaign"]').tap()
    page.locator('[data-td-action="resume"]').tap()
    expect(site).to_have_accessible_name(re.compile("Lotus Bell, level 1"))
    page.wait_for_function("() => bellIdle")
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""() => {
        const s=game.td;
        s.hero.cooldown=99;s.spawnTimer=99;
        s.enemies=[{id:51,type:'scout',hp:500,maxHp:500,shield:0,progress:1}];
    }""")
    page.wait_for_function("() => bellAttack && bellZone")
    page.wait_for_function("() => game.td.enemies.some(e=>e.hp<500 && e.slow>0)")
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: Lotus Bell placement, restore, fixed-area tell and slowdown passed.")
