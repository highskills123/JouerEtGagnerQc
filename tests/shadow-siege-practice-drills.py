"""Mobile smoke: choose a drill without unlocking a campaign mission."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    page = browser.new_page(viewport={"width":390,"height":844},is_mobile=True,has_touch=True)
    errors = []
    page.on("pageerror",lambda exc: errors.append(str(exc)))
    page.goto(os.getenv("SHADOW_SIEGE_URL","http://127.0.0.1:8765/"))
    for sel in ('nav [data-nav="games"]','[data-game="tower"]','[data-td-drill="shields"]'):
        page.locator(sel).tap()
    expect(page.locator('[data-td-map="5"]')).to_be_disabled()
    expect(page.locator('.td-practice-panel')).to_contain_text('Void Citadel · 850')
    page.locator('[data-td-action="practice"]').tap()
    expect(page.locator('#td-gold')).to_have_text('850')
    expect(page.locator('#td-next-wave')).to_contain_text('3 Sentinel')
    assert page.evaluate("game.td.scenario==='shields' && game.td.map===5")
    page.locator('[data-td-action="wave"]').tap()
    assert page.evaluate("game.td.spawnQueue.join(',')") == 'shield,armor,shield,armor,shield'
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')") is None
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: selected drill changes map and wave, with no campaign unlock or save.")
