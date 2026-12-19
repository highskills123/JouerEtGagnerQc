"""Mobile smoke: route coverage follows deployment, sales and wave launch."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    page = browser.new_page(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True)
    errors = []
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))
    for selector in ('nav [data-nav="games"]','[data-game="tower"]','[data-td-map="0"]','[data-td-action="coverage"]'):
        page.locator(selector).tap()
    status = page.locator('.td-coverage-caption')
    expect(status).to_contain_text('0/17 path tiles covered')
    page.locator('[data-td-cell="11"]').tap()
    expect(page.locator('.td-coverage-dot.covered').first).to_be_visible()
    assert page.locator('.td-coverage-dot.uncovered').count() < 17
    page.locator('[data-td-action="sell"]').tap()
    expect(status).to_contain_text('0/17 path tiles covered')
    page.locator('[data-td-action="wave"]').tap()
    expect(page.locator('.td-coverage-dot')).to_have_count(0)
    expect(page.locator('[data-td-action="coverage"]')).to_have_count(0)
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: route overlays update with placement and sale and stay out of combat.")
