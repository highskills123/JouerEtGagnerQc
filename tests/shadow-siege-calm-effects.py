"""A local calm mode removes ambient canvas particles without stopping play."""
import os
from playwright.sync_api import expect, sync_playwright
with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH","/usr/bin/chromium"))
    page=browser.new_page(viewport={"width":390,"height":844},is_mobile=True,has_touch=True)
    errors=[]
    page.on("pageerror",lambda exc:errors.append(str(exc)))
    page.add_init_script("""window.petals=0;
    const ellipse=CanvasRenderingContext2D.prototype.ellipse;
    CanvasRenderingContext2D.prototype.ellipse=function(...args){
        if(args[2]===3&&args[3]===1.5)window.petals++;
        return ellipse.apply(this,args);
    };""")
    page.goto(os.getenv("SHADOW_SIEGE_URL","http://127.0.0.1:8765/"))
    def tower():
        for sel in ('nav [data-nav="games"]','[data-game="tower"]'):
            page.locator(sel).tap()
    def run():
        page.locator('[data-td-action="practice"]').tap()
    tower()
    button=page.locator('[data-td-action="calmEffects"]')
    expect(button).to_have_attribute('aria-pressed','false')
    run()
    assert page.evaluate('petals')>0
    page.locator('[data-td-action="campaign"]').tap()
    button.tap()
    expect(button).to_have_attribute('aria-pressed','true')
    page.reload()
    tower()
    expect(button).to_have_attribute('aria-pressed','true')
    run()
    expect(page.locator('.td-game')).to_have_attribute('data-effects','calm')
    page.locator('[data-td-action="wave"]').tap()
    page.wait_for_function("() => game.td.enemies.some(e=>e.progress>0)")
    assert page.evaluate('petals')==0
    page.emulate_media(reduced_motion='reduce')
    page.evaluate("localStorage.setItem('play-earn-td-effects-v1','full')")
    page.reload()
    tower()
    expect(button).to_be_disabled()
    expect(button).to_contain_text('device setting')
    run()
    expect(page.locator('.td-game')).to_have_attribute('data-effects','calm')
    assert not errors,errors
    browser.close()
    print("Calm removes actual petals, preserves enemy movement and honors device accessibility.")
