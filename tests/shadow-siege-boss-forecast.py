"""Actual campaign boss schedule on cards and the read-only territory briefing."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    before=page.evaluate('()=>({...localStorage})')
    cards=page.locator('[data-td-map]')
    expect(cards).to_have_count(16)
    expect(cards.nth(0).locator('.td-map-boss')).to_have_text('♜ Void Lord')
    expect(cards.nth(11)).to_be_disabled()
    expect(cards.nth(11).locator('.td-map-boss')).to_have_text('♜ Mist Regent · Void Lord')
    page.locator('[data-td-action="terrainBrief"]').tap()
    expect(page.locator('.td-boss-forecast-list')).to_contain_text('Wave 10 · Void Lord')
    for _ in range(11):page.locator('[data-td-action="briefNext"]').tap()
    expect(page.locator('.td-boss-forecast-list li')).to_have_text(['Wave 10 · Mist Regent','Wave 20 · Void Lord'])
    page.locator('[data-td-action="briefNext"]').tap()
    expect(page.locator('.td-boss-forecast-list li')).to_have_text(['Wave 11 · Tempest King','Wave 16 · Mist Regent','Wave 22 · Astral Matriarch'])
    page.locator('[data-td-action="briefNext"]').tap()
    expect(page.locator('.td-boss-forecast-list li')).to_have_text(['Wave 12 · Jade Sovereign','Wave 18 · Astral Matriarch','Wave 24 · The Chronarch'])
    page.locator('[data-td-action="briefNext"]').tap()
    expect(page.locator('.td-boss-forecast-list li')).to_have_text(['Wave 13 · Tempest King','Wave 20 · The Chronarch','Wave 26 · The Archivist'])
    assert page.evaluate('()=>({...localStorage})')==before
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
    assert not errors,errors
    b.close()
    print('All realms announce actual bosses and detailed wave numbers without unlocking or changing saves.')
