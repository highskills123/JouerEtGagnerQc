"""Place, restore, and fight with Prism Scribe on a narrow touch screen."""
import os
import re
from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.environ["CHROMIUM_PATH"])
    page = browser.new_page(viewport={"width":320,"height":720},is_mobile=True,has_touch=True)
    errors = []
    page.on("pageerror", lambda error: errors.append(str(error)))
    page.add_init_script("""window.prismPoses=[];
        const ctx=CanvasRenderingContext2D.prototype, draw=ctx.drawImage;
        ctx.drawImage=function(img,...args){
            if(img.src?.endsWith('/td-guardian-atlas.svg') && args[1]===384 && prismPoses.length<400)
                prismPoses.push(args[0]);
            return draw.call(this,img,...args);
        };""")
    page.goto(os.environ["SHADOW_SIEGE_URL"])
    page.locator('nav [data-nav="games"]').tap()
    page.locator('[data-game="tower"]').tap()
    page.locator('[data-td-map="0"]').tap()
    card = page.get_by_role("button",name=re.compile("Prism Scribe.*100 gold"))
    card.tap()
    expect(page.locator('.td-description')).to_contain_text("60% more damage to shields")
    site = page.locator('[data-td-cell="11"]')
    site.tap()
    expect(page.locator('#td-gold')).to_have_text('145')
    expect(site).to_have_accessible_name(re.compile(r"Prism Scribe, level 1 at 2, 2"))
    page.wait_for_function("() => prismPoses.includes(0)")
    assert page.evaluate("() => document.documentElement.scrollWidth === window.innerWidth")
    page.get_by_role('button', name='Upgrade · 80 gold').tap()
    expect(page.locator('#td-gold')).to_have_text('65')
    page.locator('[data-td-action="campaign"]').tap()
    page.locator('[data-td-action="resume"]').tap()
    site.tap()
    expect(page.locator(".td-upgrade h3")).to_contain_text("Prism Scribe · Lv. 2")
    page.get_by_text("Enemy status symbols", exact=True).tap()
    expect(page.get_by_text("Ward silenced",exact=False)).to_be_visible()
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""() => {
        const s=game.td;
        s.hero.cooldown=99;s.spawnTimer=99;
        s.enemies=[{id:51,type:'warden',hp:500,maxHp:500,shield:0,progress:1}];
    }""")
    page.wait_for_function("() => game.td.enemies.some(e=>e.wardMuted>0) && prismPoses.some(p=>p>0)")
    assert not errors,errors
    browser.close()
    print("Mobile Chromium: Prism purchase, reload, combat, status key and distinct attack pose passed.")
