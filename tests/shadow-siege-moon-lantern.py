"""Mobile smoke: Moon District previews and deploys a faster guardian."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    page = browser.new_page(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True)
    errors = []
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))
    for selector in ('nav [data-nav="games"]','[data-game="tower"]','[data-td-action="terrainBrief"]','[data-td-action="briefNext"]'):
        page.locator(selector).tap()
    expect(page.locator('circle.td-brief-terrain-mark')).to_have_count(3)
    expect(page.get_by_role('region',name='Terrain briefing')).to_contain_text('Moon Lantern')
    page.locator('[data-td-map="1"]').tap()
    expect(page.locator('.td-terrain-marker')).to_have_count(3)
    page.locator('[data-td-action="plan"]').tap()
    page.locator('[data-td-cell="22"]').tap()
    expect(page.locator('.td-plan-details')).to_contain_text('0.58s per attack')
    page.locator('[data-td-cell="23"]').tap()
    expect(page.locator('.td-plan-details')).to_contain_text('0.49s per attack')
    expect(page.locator('.td-plan-details')).to_contain_text('15% shorter attack cooldown')
    expect(page.locator('#td-gold')).to_have_text('280')
    page.locator('[data-td-action="deployPlan"]').tap()
    expect(page.locator('.td-upgrade')).to_contain_text('Moon Lantern')
    expect(page.locator('.td-upgrade')).to_contain_text('0.49 SEC')
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: Moon Lantern map briefing, placement interval and deployed stats passed.")
