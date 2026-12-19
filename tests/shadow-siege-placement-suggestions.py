"""Mobile smoke: suggested tile previews without purchase, then deploys once."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    page = browser.new_page(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True)
    errors = []
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))
    for selector in ('nav [data-nav="games"]','[data-game="tower"]','[data-td-map="0"]','[data-td-action="plan"]'):
        page.locator(selector).tap()
    hints = page.locator('[data-td-action="suggestPlacement"]')
    expect(hints).to_have_count(3)
    cell = hints.first.get_attribute('data-td-suggest')
    hints.first.tap()
    expect(hints.first).to_have_attribute('aria-pressed','true')
    expect(page.locator('#td-gold')).to_have_text('245')
    expect(page.locator('.td-plan-details')).to_contain_text('path tiles in range')
    assert page.evaluate('game.td.towers.length') == 0
    page.locator('[data-td-action="deployPlan"]').tap()
    assert page.evaluate('game.td.towers[0].cell') == int(cell)
    page.locator('[data-td-action="plan"]').tap()
    expect(hints).to_have_count(3)
    assert hints.first.get_attribute('data-td-suggest') != cell
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: suggestions preview for free and recalculate after deployment.")
