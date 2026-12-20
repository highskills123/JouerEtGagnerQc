"""Mobile touch smoke: preview at the cap, then sell and redeploy."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    page = browser.new_page(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True)
    errors = []
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))
    for selector in ('nav [data-nav="games"]', '[data-game="tower"]', '[data-td-drill="lanterns"]'):
        page.locator(selector).tap()
    expect(page.locator('.td-practice-panel')).to_contain_text('Moon District · 720')
    page.locator('[data-td-action="practice"]').tap()
    counter = page.locator('#td-guardian-limit')
    expect(counter).to_have_text('0/3 guardians deployed')
    for cell in (23, 46, 52, 53):
        page.locator(f'[data-td-cell="{cell}"]').tap()
    expect(counter).to_have_text('3/3 guardians deployed')
    expect(page.locator('#td-gold')).to_have_text('510')
    expect(page.locator('#td-notice')).to_contain_text('Guardian limit reached')
    page.locator('[data-td-action="plan"]').tap()
    page.locator('[data-td-cell="53"]').tap()
    expect(page.locator('[data-td-action="deployPlan"]')).to_be_disabled()
    expect(page.locator('.td-plan-details')).to_contain_text('Sell a guardian')
    page.locator('[data-td-action="plan"]').tap()
    page.locator('[data-td-cell="23"]').tap()
    page.locator('[data-td-action="sell"]').tap()
    expect(counter).to_have_text('2/3 guardians deployed')
    page.locator('[data-td-cell="53"]').tap()
    expect(counter).to_have_text('3/3 guardians deployed')
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')") is None
    assert not errors, errors
    browser.close()
    print("Three Lanterns enforces the cap on mobile without blocking preview or redeployment.")
