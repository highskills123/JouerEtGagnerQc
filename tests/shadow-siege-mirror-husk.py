"""Check mobile scouting, both Mirror sprites, and stable progress when a Husk splits."""
import os
from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.environ["CHROMIUM_PATH"])
    page = browser.new_page(viewport={"width": 320, "height": 720}, is_mobile=True,
                            has_touch=True, reduced_motion="reduce")
    errors = []
    page.on("pageerror", lambda error: errors.append(str(error)))
    page.add_init_script("""window.mirrorFrames={};
        const ctx=CanvasRenderingContext2D.prototype, draw=ctx.drawImage;
        ctx.drawImage=function(image,...args){
            if(image.src?.endsWith('/td-enemy-atlas.svg') && [768,832].includes(args[1]))
                window.mirrorFrames[args[1]]=(window.mirrorFrames[args[1]]||0)+1;
            return draw.call(this,image,...args);
        };""")
    page.goto(os.environ["SHADOW_SIEGE_URL"])
    page.locator('nav [data-nav="games"]').tap()
    page.locator('[data-game="tower"]').tap()
    page.locator('[data-td-map="0"]').tap()
    page.evaluate("""() => {
        game.td=TowerDefense.create(5,{hero:"ren"});
        game.td.wave=7;
        render();
    }""")
    page.get_by_role("button", name="Scout next wave").tap()
    expect(page.locator('#td-wave-intel')).to_contain_text("two fast splinters")
    expect(page.locator('#td-wave-intel')).to_contain_text("1 × Mirror Husk")
    expect(page.locator('#td-wave-intel')).to_contain_text("burning when defeated")
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""() => {
        const s=game.td;
        s.hero.cooldown=99;
        while (!s.enemies.some(e=>e.type==='husk') && s.elapsed<12) TowerDefense.step(s,.05);
        s.spawnTimer=99;
    }""")
    page.wait_for_function("() => window.mirrorFrames[768]>0")
    assert page.evaluate("""() => {
        const s=game.td, e=s.enemies.find(x=>x.type==='husk');
        const before=TowerDefense.waveRemaining(s);
        e.hp=0;
        TowerDefense.step(s,.025);
        return s.enemies.filter(x=>x.type==='splinter').length===2 && TowerDefense.waveRemaining(s)===before;
    }""")
    page.wait_for_function("() => window.mirrorFrames[832]>=2")
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: Mirror Husk and both splinters appear without reversing wave progress.")
