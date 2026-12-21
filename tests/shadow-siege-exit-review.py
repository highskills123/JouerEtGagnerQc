"""Confirm returning to maps without relying on browser modal dialogs."""
import os
from playwright.sync_api import expect, sync_playwright

with sync_playwright() as playwright:
    browser=playwright.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH","/usr/bin/chromium"))
    page=browser.new_page(viewport={"width":320,"height":720},is_mobile=True,has_touch=True)
    errors=[]
    dialogs=[]
    page.on("pageerror",lambda error: errors.append(str(error)))
    page.on("dialog",lambda dialog: (dialogs.append(dialog.message),dialog.dismiss()))
    page.goto(os.getenv("SHADOW_SIEGE_URL","http://127.0.0.1:8765/"))
    for selector in ('nav [data-nav="games"]','[data-game="tower"]','[data-td-map="0"]',
                     '[data-td-cell="11"]','[data-td-action="wave"]'):
        page.locator(selector).tap()
    saves="() => [localStorage.getItem('play-earn-td-save-v1'),localStorage.getItem('play-earn-td-save-backup-v1')]"
    before=page.evaluate(saves)
    maps=page.get_by_role('button',name='Maps',exact=True)
    maps.tap()
    review=page.get_by_role('region',name='Return to maps?')
    expect(review).to_contain_text('The current wave is not saved')
    stay=review.get_by_role('button',name='Stay in battle')
    leave=review.get_by_role('button',name='Return to maps')
    expect(stay).to_be_focused()
    clock=page.evaluate("() => game.td.elapsed")
    page.wait_for_timeout(250)
    assert page.evaluate("() => game.td.elapsed") == clock
    assert page.evaluate(saves)==before
    stay.tap()
    expect(review).to_have_count(0)
    expect(maps).to_be_focused()
    expect(page.locator('#td-battle-phase')).to_have_text('Defending · Wave 1')
    maps.tap()
    page.evaluate("""() => {
        Object.defineProperty(document,'hidden',{value:true,configurable:true});
        document.dispatchEvent(new Event('visibilitychange'));
        delete document.hidden;
        document.dispatchEvent(new Event('visibilitychange'));
    }""")
    quick_resume=page.locator('[data-td-action="resumeAway"]')
    expect(quick_resume).to_have_count(0)
    stay.tap()
    expect(quick_resume).to_be_visible()
    quick_resume.tap()
    expect(page.locator('#td-battle-phase')).to_have_text('Defending · Wave 1')
    pause=page.locator('[data-td-action="pause"]')
    pause.tap()
    maps.tap()
    stay.tap()
    expect(page.locator('#td-battle-phase')).to_have_text('Paused · Wave 1')
    maps.tap()
    assert page.evaluate("() => document.documentElement.scrollWidth===window.innerWidth")
    leave.tap()
    assert page.evaluate("() => game.td === null") and page.evaluate(saves)==before
    resume=page.locator('[data-td-action="resume"]')
    expect(resume).to_be_focused()
    resume.tap()
    expect(page.locator('[data-td-action="wave"]')).to_have_text('Start wave 1')
    assert page.evaluate("() => game.td.phase==='build' && game.td.towers[0].cell===11")
    assert page.evaluate(saves)==before and not errors and not dialogs,(errors,dialogs)
    browser.close()
    print("Exit review holds combat, preserves manual pause and resumes from the unchanged checkpoint.")
