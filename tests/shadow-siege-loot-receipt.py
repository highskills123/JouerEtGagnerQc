"""Mobile smoke: battle loot receipt matches saved gear and forge shard rewards."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    for full in (False, True):
        page = browser.new_page(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True)
        errors = []
        page.on("pageerror", lambda exc: errors.append(str(exc)))
        page.add_init_script("""localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify({
           records:{},talents:{},shards:3,loot:Array.from({length:LEN},(_,i)=>({id:'old'+i,tier:0,slot:'Ring'}))
        }));""".replace('LEN', '60' if full else '0'))
        page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))
        for selector in ('nav [data-nav="games"]','[data-game="tower"]','[data-td-map="0"]','[data-td-action="wave"]'):
            page.locator(selector).tap()
        page.evaluate("""() => {
          const s=game.td;s.kills=20;s.wave=s.totalWaves;s.spawnQueue=[];s.enemies=[];
        }""")
        receipt = page.locator('.td-battle-loot')
        expect(receipt).to_contain_text('+6 forge shards · 1 from defeats · 5 victory bonus')
        saved = page.evaluate("JSON.parse(localStorage.getItem('play-earn-td-campaign-v2'))")
        assert saved['shards'] == 9
        if full:
            expect(receipt).to_contain_text('Inventory full (60/60)')
            assert len(saved['loot']) == 60
        else:
            assert len(saved['loot']) == 1
            prize = saved['loot'][0]
            tier = ['Common','Rare','Epic','Legendary','Mythic'][prize['tier']]
            expect(receipt).to_contain_text(f"New gear: {tier} {prize['slot']}")
        assert not errors, errors
        page.close()
    browser.close()
    print("Mobile Chromium: gear drop, full inventory and exact shard receipt passed.")
