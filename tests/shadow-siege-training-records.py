"""Mobile: best records survive reload without altering campaign progress."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    page = browser.new_page(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True)
    errors = []
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))

    def open_tower():
        for sel in ('nav [data-nav="games"]', '[data-game="tower"]'):
            page.locator(sel).tap()

    def start():
        page.locator('[data-td-action="practice"]').tap()

    def settle(lives, max_lives, phase):
        # Resolve a fixture without waiting for three simulated waves.
        page.evaluate(
            "([lives,maxLives,phase]) => Object.assign(game.td,{lives,maxLives,phase,wave:3})",
            [lives, max_lives, phase],
        )
        expect(page.locator(".td-result")).to_be_visible()
        expect(page.locator('.td-result [data-action="finish"]')).to_have_count(0)

    open_tower()
    page.locator('[data-td-map="0"]').tap()
    saves = "() => ['play-earn-td-save-v1','play-earn-td-campaign-v2'].map(k=>localStorage.getItem(k))"
    original = page.evaluate(saves)
    assert original[0] is not None
    page.locator('[data-td-action="campaign"]').tap()
    start()
    settle(8, 10, "won")
    expect(page.locator(".td-training-best")).to_have_text("New personal best: 80% shrine health (8/10)")
    start()
    settle(15, 20, "won")
    expect(page.locator(".td-training-best")).to_have_text("Personal best: 80% shrine health (8/10)")
    start()
    settle(0, 10, "lost")
    expect(page.locator(".td-training-best")).to_have_text("Personal best: 80% shrine health (8/10)")
    assert page.evaluate(saves) == original

    page.reload()
    open_tower()
    expect(page.locator(".td-training-best")).to_have_text("Personal best: 80% shrine health (8/10)")
    page.locator('[data-td-difficulty]:not([data-td-difficulty="normal"])').first.tap()
    expect(page.locator(".td-training-best")).to_have_text("No clear recorded on this difficulty.")
    page.locator('[data-td-difficulty="normal"]').tap()
    page.locator('[data-td-drill="shields"]').tap()
    expect(page.locator(".td-training-best")).to_have_text("No clear recorded on this difficulty.")
    page.locator('[data-td-drill="mixed"]').tap()
    page.locator('[data-td-kit="fixed"]').tap()
    expect(page.locator('[data-td-kit="fixed"]')).to_have_attribute("aria-pressed", "true")
    expect(page.locator(".td-training-best")).to_have_text("No clear recorded on this difficulty.")
    page.locator('[data-td-hero="ren"]').tap()
    start()
    assert page.evaluate("game.td.fixedKit && game.td.hero.type === 'akira' && game.td.hero.rank === 1")
    settle(6, 10, "won")
    expect(page.locator(".td-training-best")).to_have_text("New personal best: 60% shrine health (6/10)")
    page.locator('.td-result [data-td-action="campaign"]').tap()
    page.locator('[data-td-kit="own"]').tap()
    expect(page.locator(".td-training-best")).to_have_text("Personal best: 80% shrine health (8/10)")
    page.locator('[data-td-kit="fixed"]').tap()
    expect(page.locator(".td-training-best")).to_have_text("Personal best: 60% shrine health (6/10)")
    assert page.evaluate(saves) == original
    assert not errors, errors
    browser.close()
    print("Training records persist per scenario, difficulty and kit; campaign data is unchanged.")
