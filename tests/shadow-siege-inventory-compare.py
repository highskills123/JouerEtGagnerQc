"""Mobile smoke: compare hero gear before purchase-free equip and keep filters read-only."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    page = browser.new_page(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True)
    errors = []
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.add_init_script("""localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify({
       records:{},talents:{},spent:0,loot:[
         {id:'old',slot:'Ring',tier:1,owner:'akira'},
         {id:'upgrade',slot:'Ring',tier:3,owner:null},
         {id:'neighbor',slot:'Amulet',tier:2,owner:'yuki'}
       ]
    }));""")
    page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))
    for selector in ('nav [data-nav="games"]','[data-game="tower"]'):
        page.locator(selector).tap()
    region = page.get_by_role('region',name='Hero inventory')
    expect(region.get_by_role('list',name='Akira equipment')).to_contain_text('Rare · +2 power')
    expect(region.locator('.td-loot-row').filter(has_text='Legendary Ring')).to_contain_text('+2 power if equipped')
    expect(region.locator('.td-loot-row').filter(has_text='Epic Amulet')).to_contain_text('On Yuki')
    expect(region.locator('[data-td-loot="neighbor"]')).to_have_text('Transfer')
    before = page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")
    region.get_by_role('button',name='Unequipped').tap()
    expect(region.locator('.td-loot-row')).to_have_count(1)
    assert page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')") == before
    region.locator('[data-td-loot="upgrade"]').tap()
    expect(region.get_by_role('list',name='Akira equipment')).to_contain_text('Legendary · +4 power')
    expect(region.locator('.td-loot-row').filter(has_text='Rare Ring')).to_contain_text('-2 power if equipped')
    region.get_by_role('button',name='On this hero').tap()
    expect(region.locator('.td-loot-row')).to_contain_text('Legendary Ring')
    page.locator('[data-td-hero="yuki"]').tap()
    expect(region.locator('.td-loot-row')).to_contain_text('Epic Amulet')
    page.locator('[data-td-map="0"]').tap()
    assert page.evaluate("game.td.hero.loot") == 3
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: gear comparison, filter, equip, hero switch and battle power passed.")
