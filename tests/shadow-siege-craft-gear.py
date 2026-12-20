"""Mobile smoke: deterministic gear crafting honors cost, capacity and equipment power."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    for full in (False, True):
        page = browser.new_page(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True)
        errors = []
        page.on("pageerror", lambda exc: errors.append(str(exc)))
        page.add_init_script("""localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify({
           records:{},talents:{},shards:27,loot:Array.from({length:LEN},(_,i)=>({id:'old'+i,tier:0,slot:'Ring'}))
        }));""".replace('LEN', '60' if full else '0'))
        page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))
        for selector in ('nav [data-nav="games"]','[data-game="tower"]','[data-td-action="craftToggle"]'):
            page.locator(selector).tap()
        craft = page.get_by_role('region',name='Craft gear')
        craft.get_by_role('button',name='Amulet').tap()
        craft.get_by_role('button',name='Rare',exact=True).tap()
        expect(craft).to_contain_text('Rare Amulet · +2 equipment power')
        saved = "JSON.parse(localStorage.getItem('play-earn-td-campaign-v2'))"
        assert page.evaluate(saved)['shards'] == 27
        confirm = craft.get_by_role('button',name='Craft · 22 shards')
        if full:
            expect(confirm).to_be_disabled()
            expect(craft).to_contain_text('Inventory full')
            assert len(page.evaluate(saved)['loot']) == 60
        else:
            expect(craft).to_contain_text('5 forge shards left')
            confirm.tap()
            expect(craft).to_contain_text('Need 17 more forge shards')
            expect(confirm).to_be_disabled()
            after = page.evaluate(saved)
            assert after['shards'] == 5 and len(after['loot']) == 1
            prize = after['loot'][0]
            assert (prize['slot'],prize['tier'],prize['owner']) == ('Amulet',1,None)
            page.locator('[data-td-loot="'+prize['id']+'"]').tap()
            page.locator('[data-td-map="0"]').tap()
            assert page.evaluate('game.td.hero.loot') == 2
        assert not errors, errors
        page.close()
    browser.close()
    print("Mobile Chromium: selected gear, balance, full bag and equipped power passed.")
