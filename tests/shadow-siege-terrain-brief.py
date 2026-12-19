"""Mobile smoke: scout campaign terrain without affecting missions or saves."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    page = browser.new_page(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True)
    errors = []
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))
    page.locator('nav [data-nav="games"]').tap()
    page.locator('[data-game="tower"]').tap()
    page.locator('[data-td-action="terrainBrief"]').tap()
    brief = page.get_by_role("region", name="Terrain briefing")
    expect(brief.get_by_role("heading")).to_contain_text("Sakura Gate")
    expect(brief).to_contain_text("245 gold")
    expect(brief.get_by_role("img")).to_have_accessible_name("Enemy route: 4 bends from the blue gate to the gold shrine")
    page.locator('[data-td-difficulty="hard"]').tap()
    expect(brief).to_contain_text("235 gold")
    expect(brief).to_contain_text("12 shrine lives")
    for _ in range(3):
        brief.get_by_role("button", name="Next").tap()
    expect(brief.get_by_role("heading")).to_contain_text("Frozen Peaks")
    expect(brief).to_contain_text("Enemies resist slows")
    expect(brief).to_contain_text("Clear Crimson Shrine to unlock")
    expect(page.locator('[data-td-map="3"]')).to_be_disabled()
    assert page.evaluate("!game.td && !localStorage.getItem('play-earn-td-save-v1')")
    page.locator('[data-td-map="0"]').tap()
    expect(page.locator('#td-gold')).to_have_text("235")
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: terrain briefing tracks difficulty and does not unlock maps or alter saves.")
