"""Mobile browser: real equipment and a battle checkpoint survive a reload in V60."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    page = browser.new_page(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True)
    errors = []
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.add_init_script("""if(!localStorage.getItem('play-earn-td-campaign-v2'))
      localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify({
        records:{},talents:{},shards:22,loot:[{id:'ring',tier:1,slot:'Ring',owner:'akira',protected:true}]
      }));""")
    page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))
    def open_game():
        for selector in ('nav [data-nav="games"]','[data-game="tower"]'):
            page.locator(selector).tap()
    open_game()
    for selector in ('[data-td-action="refineStart"][data-td-item="ring"]','[data-td-action="refineConfirm"]',
                     '[data-td-map="0"]','[data-td-cell="11"]','[data-td-action="wave"]'):
        page.locator(selector).tap()
    page.evaluate("() => {game.td.spawnQueue=[];game.td.enemies=[];}")
    expect(page.locator('[data-td-action="wave"]')).to_have_text('Start wave 2')
    page.reload()
    open_game()
    expect(page.get_by_role('list',name='Akira equipment')).to_contain_text('Epic · +3 power')
    expect(page.locator('[data-td-salvage="ring"]')).to_be_disabled()
    page.locator('[data-td-action="resume"]').tap()
    expect(page.locator('[data-td-action="wave"]')).to_have_text('Start wave 2')
    assert page.evaluate("game.td.hero.loot===3 && game.td.towers.length===1 && game.td.towers[0].cell===11")
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: permanent gear and wave checkpoint survive a reload.")
