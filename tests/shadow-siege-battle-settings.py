"""Battle settings preserve the exact paused encounter and keyboard focus."""
import os
from playwright.sync_api import expect, sync_playwright
with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH","/usr/bin/chromium"))
    page=browser.new_page(viewport={"width":320,"height":720},is_mobile=True,has_touch=True)
    errors=[]
    page.on("pageerror",lambda exc:errors.append(str(exc)))
    page.goto(os.getenv("SHADOW_SIEGE_URL","http://127.0.0.1:8765/"))
    for sel in ('nav [data-nav="games"]','[data-game="tower"]','[data-td-map="0"]',
                '[data-td-action="wave"]','[data-td-action="pause"]'):
        page.locator(sel).tap()
    snapshot="""() => ({state:JSON.stringify(game.td),save:localStorage.getItem('play-earn-td-save-v1')})"""
    initial=page.evaluate(snapshot)
    assert initial['save']
    toggle=page.locator('[data-td-action="battleSettings"]')
    panel=page.locator('#td-battle-settings-panel')
    expect(panel).to_be_hidden()
    toggle.tap()
    expect(toggle).to_be_focused()
    expect(toggle).to_have_attribute('aria-expanded','true')
    soft=panel.locator('[data-td-volume="soft"]')
    soft.tap()
    expect(soft).to_be_focused()
    expect(soft).to_have_attribute('aria-pressed','true')
    calm=panel.locator('[data-td-action="calmEffects"]')
    calm.tap()
    expect(calm).to_be_focused()
    expect(page.locator('.td-game')).to_have_attribute('data-effects','calm')
    expect(page.locator('#td-battle-phase')).to_have_text('Paused · Wave 1')
    assert page.evaluate(snapshot)==initial
    toggle.tap()
    expect(panel).to_be_hidden()
    page.locator('[data-td-action="pause"]').tap()
    expect(page.locator('#td-battle-phase')).to_have_text('Defending · Wave 1')
    assert page.evaluate('document.documentElement.scrollWidth===window.innerWidth')
    assert not errors,errors
    browser.close()
    print("Battle settings keep focus, save and paused wave unchanged on a 320px screen.")
