"""Mobile smoke: visible terrain bonus is reflected in plan and deployed guardian."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    page = browser.new_page(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True)
    errors = []
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))
    for selector in ('nav [data-nav="games"]','[data-game="tower"]','[data-td-action="terrainBrief"]'):
        page.locator(selector).tap()
    expect(page.locator('.td-brief-terrain-mark')).to_have_count(3)
    expect(page.get_by_role('region',name='Terrain briefing')).to_contain_text('Sakura Perch')
    page.locator('[data-td-map="0"]').tap()
    expect(page.locator('.td-terrain-marker')).to_have_count(3)
    page.locator('[data-td-action="plan"]').tap()
    page.locator('[data-td-cell="44"]').tap()
    expect(page.locator('.td-plan-details')).to_contain_text('2.00 range')
    expect(page.locator('.td-plan-details')).to_contain_text('+0.35 range')
    expect(page.locator('#td-gold')).to_have_text('245')
    page.locator('[data-td-action="deployPlan"]').tap()
    expect(page.locator('.td-upgrade')).to_contain_text('Sakura Perch')
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: Sakura perch marks, zero-cost planning and deployed range verified.")
