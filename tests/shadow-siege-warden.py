"""Exercise Warden reconnaissance, target controls, aura and sprite on a phone viewport."""
import os
from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.environ["CHROMIUM_PATH"])
    page = browser.new_page(viewport={"width": 320, "height": 720}, is_mobile=True, has_touch=True,
                            reduced_motion="reduce")
    errors = []
    page.on("pageerror", lambda error: errors.append(str(error)))
    page.add_init_script("""window.wardenDrawn=false;
        window.wardLink=false;
        const ctx=CanvasRenderingContext2D.prototype, image=ctx.drawImage, stroke=ctx.stroke;
        ctx.drawImage=function(img,...args){
            if (img.src?.endsWith('/td-enemy-atlas.svg') && args[1]===704) window.wardenDrawn=true;
            return image.call(this,img,...args);
        };
        ctx.stroke=function(...args){
            if(this.strokeStyle==='#ffc872b0' || this.strokeStyle==='rgba(255, 200, 114, 0.69)')
                window.wardLink=true;
            return stroke.apply(this,args);
        };""")
    page.goto(os.environ["SHADOW_SIEGE_URL"])
    page.locator('nav [data-nav="games"]').tap()
    page.locator('[data-game="tower"]').tap()
    page.locator('[data-td-map="0"]').tap()
    page.evaluate("""() => {
        game.td=TowerDefense.create(4,{hero:"akira"});
        game.td.wave=6;
        render();
    }""")
    page.get_by_role("button", name="Scout next wave").tap()
    expect(page.locator('#td-wave-intel')).to_contain_text("Lantern Wardens cut normal damage")
    expect(page.locator('#td-wave-intel')).to_contain_text("1 × Lantern Warden")
    cell = page.evaluate("() => Array.from({length:80},(_,i)=>i).find(i=>!game.td.pathSet.has(i))")
    page.locator(f'[data-td-cell="{cell}"]').tap()
    target = page.get_by_role("button", name="Wardens", exact=True)
    target.tap()
    expect(target).to_have_attribute("aria-pressed", "true")
    expect(target).to_have_accessible_description("Attack Lantern Wardens in range first, otherwise target the enemy closest to the shrine.")
    assert target.bounding_box()["height"] >= 44 and target.bounding_box()["width"] >= 44
    assert page.evaluate("() => document.documentElement.scrollWidth === window.innerWidth")
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""() => {
        const s=game.td;
        s.hero.cooldown=99;
        for(const tower of s.towers)tower.cooldown=99;
        while (!s.enemies.some(e=>e.type==='warden') && s.elapsed<10) TowerDefense.step(s,.05);
    }""")
    page.wait_for_function("() => window.wardenDrawn && window.wardLink")
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: Warden scouting, touch priority, original sprite and calm-mode links passed.")
