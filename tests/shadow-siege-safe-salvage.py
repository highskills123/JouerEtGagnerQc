"""Mobile smoke: gear locks persist and salvage spends an item only on confirmation."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    page = browser.new_page(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True)
    errors = []
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.add_init_script("""if(!localStorage.getItem('play-earn-td-campaign-v2'))
      localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify({records:{},talents:{},spent:0,shards:3,loot:[
         {id:'keep',slot:'Ring',tier:3,owner:null},
         {id:'break',slot:'Armor',tier:1,owner:null},
         {id:'inuse',slot:'Amulet',tier:0,owner:'akira'}
      ]}));""")
    page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))
    def open_game():
        for selector in ('nav [data-nav="games"]','[data-game="tower"]'):
            page.locator(selector).tap()
    open_game()
    page.locator('[data-td-action="lootProtect"][data-td-item="keep"]').tap()
    expect(page.locator('[data-td-salvage="keep"]')).to_be_disabled()
    page.reload()
    open_game()
    expect(page.locator('[data-td-salvage="keep"]')).to_be_disabled()
    expect(page.locator('[data-td-salvage="inuse"]')).to_be_disabled()
    page.locator('[data-td-salvage="break"]').tap()
    expect(page.locator('.td-salvage-review')).to_contain_text('Rare Armor for 4 forge shards')
    page.locator('[data-td-action="cancelSalvage"]').tap()
    expect(page.locator('.td-salvage-review')).to_have_count(0)
    expect(page.locator('[data-td-salvage="break"]')).to_be_enabled()
    page.locator('[data-td-salvage="break"]').tap()
    page.locator('[data-td-action="confirmSalvage"]').tap()
    expect(page.locator('.td-loot-notice')).to_contain_text('+4 forge shards')
    expect(page.locator('[data-td-salvage="break"]')).to_have_count(0)
    assert page.evaluate("""() => {
      const saved=JSON.parse(localStorage.getItem('play-earn-td-campaign-v2'));
      return saved.shards===7 && saved.loot.length===2 && saved.loot.find(x=>x.id==='keep').protected;
    }""")
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: persisted gear protection and guarded salvage passed.")
