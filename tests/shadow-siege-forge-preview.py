"""Mobile smoke: forge quote is read-only until confirmed."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    page = browser.new_page(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True)
    errors = []
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.add_init_script("""localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify({
       records:{},talents:{},shards:12,heroes:{yuki:{xp:0,gear:4}}
    }));""")
    page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))
    for selector in ('nav [data-nav="games"]','[data-game="tower"]','[data-td-action="forge"]'):
        page.locator(selector).tap()
    preview = page.locator('.td-forge-preview')
    expect(preview).to_contain_text('Common → Rare')
    expect(preview).to_contain_text('32.0 → 34.6 damage')
    expect(preview).to_contain_text('120.0 → 129.6 damage')
    expect(preview).to_contain_text('2 forge shards left')
    assert page.evaluate("JSON.parse(localStorage.getItem('play-earn-td-campaign-v2')).shards") == 12
    page.locator('[data-td-action="forgeCancel"]').tap()
    expect(preview).to_have_count(0)
    page.locator('[data-td-action="forge"]').tap()
    page.locator('[data-td-hero="yuki"]').tap()
    expect(preview).to_have_count(0)
    expect(page.get_by_role('region',name='Hero equipment')).to_contain_text('Maximum weapon rarity')
    page.locator('[data-td-hero="akira"]').tap()
    page.locator('[data-td-action="forge"]').tap()
    page.locator('[data-td-action="forgeConfirm"]').tap()
    expect(page.get_by_role('region',name='Hero equipment')).to_contain_text('Weapon: Rare · 2 forge shards')
    page.locator('[data-td-action="forge"]').tap()
    expect(preview).to_contain_text('Need 18 more forge shards')
    expect(page.locator('[data-td-action="forgeConfirm"]')).to_be_disabled()
    page.locator('[data-td-map="0"]').tap()
    assert page.evaluate('game.td.hero.gear') == 1
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: forge quote, confirm, balance and actual battle gear passed.")
