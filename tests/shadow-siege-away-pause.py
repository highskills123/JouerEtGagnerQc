"""Exercise visibility events as delivered to a mobile web game."""
import os
from playwright.sync_api import expect, sync_playwright

with sync_playwright() as playwright:
    browser=playwright.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH","/usr/bin/chromium"))
    page=browser.new_page(viewport={"width":320,"height":720},is_mobile=True,has_touch=True)
    errors=[]
    page.on("pageerror",lambda error: errors.append(str(error)))
    page.goto(os.getenv("SHADOW_SIEGE_URL","http://127.0.0.1:8765/"))
    for selector in ('nav [data-nav="games"]','[data-game="tower"]','[data-td-map="0"]','[data-td-cell="11"]'):
        page.locator(selector).tap()
    def visibility(hidden):
        page.evaluate("""hidden => {
            if (hidden) Object.defineProperty(document,'hidden',{value:true,configurable:true});
            else delete document.hidden;
            document.dispatchEvent(new Event('visibilitychange'));
        }""", hidden)
    checkpoint="() => [localStorage.getItem('play-earn-td-save-v1'),localStorage.getItem('play-earn-td-save-backup-v1')]"
    before=page.evaluate(checkpoint)
    visibility(True)
    visibility(False)
    assert page.evaluate("() => !game.td.paused") and page.evaluate(checkpoint)==before
    page.locator('[data-td-action="wave"]').tap()
    visibility(True)
    paused=page.evaluate("() => ({elapsed:game.td.elapsed,lives:game.td.lives,gold:game.td.gold})")
    visibility(False)
    expect(page.locator('#td-paused')).to_be_visible()
    expect(page.locator('.td-away-pause')).to_contain_text('Paused while you were away')
    expect(page.locator('#td-battle-phase')).to_have_text('Paused · Wave 1')
    page.wait_for_timeout(250)
    assert page.evaluate("() => ({elapsed:game.td.elapsed,lives:game.td.lives,gold:game.td.gold})")==paused
    assert page.evaluate(checkpoint)==before
    pause=page.locator('[data-td-action="pause"]')
    expect(pause).to_contain_text('Resume')
    quick_resume=page.get_by_role('button', name='Resume wave')
    expect(quick_resume).to_be_visible()
    assert quick_resume.bounding_box()['height']>=44
    assert quick_resume.evaluate("(el) => !!(el.compareDocumentPosition(document.querySelector('#td-canvas')) & Node.DOCUMENT_POSITION_FOLLOWING)")
    assert page.evaluate("() => document.documentElement.scrollWidth === window.innerWidth")
    expect(quick_resume).to_have_accessible_description('Paused while you were away.')
    quick_resume.tap()
    expect(page.locator('#td-battle-phase')).to_be_focused()
    expect(page.locator('.td-away-pause')).to_have_count(0)
    expect(quick_resume).to_have_count(0)
    page.wait_for_function("elapsed => game.td.elapsed>elapsed",arg=paused["elapsed"])
    pause.tap()
    visibility(True)
    visibility(False)
    expect(page.locator('#td-paused')).to_be_visible()
    expect(page.locator('.td-away-pause')).to_have_count(0)
    assert page.evaluate(checkpoint)==before
    assert not errors,errors
    browser.close()
    print("Mobile Chromium: explicit resume after backgrounding, manual pause and checkpoints preserved.")
