"""Mobile: audio is opt-in, plays via Web Audio, then stays muted on reload."""
import os
from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH","/usr/bin/chromium"))
    page=browser.new_page(viewport={"width":390,"height":844},is_mobile=True,has_touch=True)
    errors=[]
    page.on("pageerror",lambda err: errors.append(str(err)))
    page.add_init_script("""window.cueNotes=0;
    const create=AudioContext.prototype.createOscillator;
    AudioContext.prototype.createOscillator=function(){window.cueNotes++;return create.call(this);};""")
    page.goto(os.getenv("SHADOW_SIEGE_URL","http://127.0.0.1:8765/"))
    def open_tower():
        for sel in ('nav [data-nav="games"]','[data-game="tower"]'):
            page.locator(sel).tap()
    open_tower()
    button=page.get_by_role("button",name="Battle sound")
    expect(button).to_have_attribute("aria-pressed","false")
    page.locator('[data-td-action="practice"]').tap()
    assert page.evaluate("cueNotes")==0
    button.tap()
    expect(button).to_have_attribute("aria-pressed","true")
    page.wait_for_function("()=>cueNotes>=2")
    page.locator('[data-td-action="wave"]').tap()
    page.wait_for_function("()=>cueNotes>=4")
    button.tap()
    expect(button).to_have_attribute("aria-pressed","false")
    page.evaluate("Object.assign(game.td,{phase:'won',wave:3})")
    expect(page.locator(".td-result")).to_be_visible()
    assert page.evaluate("cueNotes")==4
    page.reload()
    open_tower()
    expect(button).to_have_attribute("aria-pressed","false")
    assert not errors,errors
    browser.close()
    print("Real Web Audio cues are opt-in; mute prevents result audio and survives reload.")
