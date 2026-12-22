"""V108: mobile scouting, original boss sprites, linked guards, and phase-aware meters."""
import os
from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.environ["CHROMIUM_PATH"])
    page = browser.new_page(viewport={"width":320,"height":720}, is_mobile=True, has_touch=True,
                            reduced_motion="reduce")
    errors=[]
    page.on("pageerror",lambda err:errors.append(str(err)))
    page.add_init_script("""window.empressFrames={};window.empressLink=false;
        const ctx=CanvasRenderingContext2D.prototype, draw=ctx.drawImage, stroke=ctx.stroke;
        ctx.drawImage=function(img,...args){
            if(img.src?.endsWith('/td-enemy-atlas.svg') && [896,960,1024].includes(args[1]))
                window.empressFrames[args[1]]=true;
            return draw.call(this,img,...args);
        };
        ctx.stroke=function(...args){
            if(this.strokeStyle==='#aaf5ff' && this.getLineDash().length===4)window.empressLink=true;
            return stroke.apply(this,args);
        };""")
    page.goto(os.environ["SHADOW_SIEGE_URL"])
    page.locator('nav [data-nav="games"]').tap()
    page.locator('[data-game="tower"]').tap()
    page.locator('[data-td-map="0"]').tap()
    page.evaluate("""() => {
        game.td=TowerDefense.create(9,{hero:"ren"});
        game.td.wave=7;
        render();
    }""")
    page.get_by_role("button",name="Scout next wave").tap()
    intel=page.locator("#td-wave-intel")
    expect(intel).to_contain_text("1 × Mirror Empress")
    expect(intel).to_contain_text("At 60% health")
    expect(intel).to_contain_text("reduce normal damage to her by 45%")
    page.locator('[data-td-action="wave"]').tap()
    # Advance the actual roster to the mid-boss without risking every earlier monster leaking.
    page.evaluate("""() => {
        const s=game.td;s.hero.cooldown=99;
        while (!s.enemies.some(e=>e.type==='empress')&&s.elapsed<25) {
            TowerDefense.step(s,.05);
            s.enemies=s.enemies.filter(e=>e.type==='empress');
        }
        s.spawnTimer=99;
    }""")
    bar=page.locator("#td-boss-bar")
    expect(bar).to_contain_text("MIRROR EMPRESS")
    expect(bar).to_contain_text("Crowned")
    expect(page.get_by_role("meter",name="Mirror Empress health")).to_have_attribute("aria-valuenow","100")
    page.wait_for_function("() => window.empressFrames[896]")
    page.evaluate("""() => {
        const s=game.td,boss=s.enemies.find(e=>e.type==='empress');
        boss.hp=boss.maxHp*.59;
    }""")
    expect(bar).to_contain_text("2 reflections")
    expect(page.locator("#td-eclipse-alert")).to_contain_text("Clear both mirrors")
    expect(page.get_by_role("meter",name="Mirror Empress health")).to_have_attribute("aria-valuenow","59")
    page.wait_for_function("() => window.empressFrames[960]&&window.empressFrames[1024]&&window.empressLink")
    page.evaluate("() => game.td.enemies.filter(e=>e.type==='reflection').forEach(e=>e.hp=0)")
    expect(bar).to_contain_text("Unmasked")
    expect(page.locator("#td-eclipse-alert")).to_be_hidden()
    assert page.evaluate("() => document.documentElement.scrollWidth === window.innerWidth")
    assert not errors,errors
    browser.close()
    print("Mobile Chromium: Mirror Empress roster, three unique sprites, links, health and phases passed.")
