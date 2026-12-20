"""Mobile smoke: training does not replace campaign data or award permanent rewards."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    page = browser.new_page(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True)
    errors = []
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))
    for sel in ('nav [data-nav="games"]','[data-game="tower"]','[data-td-map="0"]','[data-td-cell="11"]','[data-td-action="campaign"]'):
        page.locator(sel).tap()
    saved_js = "localStorage.getItem('play-earn-td-save-v1')"
    progress_js = "localStorage.getItem('play-earn-td-campaign-v2')"
    saved, progress = page.evaluate(saved_js), page.evaluate(progress_js)
    assert saved
    page.locator('[data-td-action="practice"]').tap()
    expect(page.locator('#td-wave')).to_have_text('0/3')
    expect(page.locator('#td-gold')).to_have_text('500')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("() => {game.td.wave=3;game.td.spawnQueue=[];game.td.enemies=[];}")
    expect(page.locator('.td-result')).to_contain_text('Practice only. No permanent rewards')
    expect(page.locator('button[data-action="finish"]')).to_have_count(0)
    assert page.evaluate("game.score") == 0
    assert page.evaluate(saved_js) == saved and page.evaluate(progress_js) == progress
    page.locator('.td-result [data-td-action="campaign"]').tap()
    page.locator('[data-td-action="resume"]').tap()
    assert page.evaluate("game.td.mode==='campaign'&&game.td.towers[0].cell===11")
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: practice is separate from campaign saves and rewards.")
