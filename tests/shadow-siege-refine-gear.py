"""Mobile smoke: existing item refinement spends exact shards, keeping ownership and protection."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    page = browser.new_page(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True)
    errors = []
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.add_init_script("""localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify({
       records:{},talents:{},shards:22,loot:[
        {id:'ring',slot:'Ring',tier:1,owner:'akira',protected:true},
        {id:'myth',slot:'Armor',tier:4,owner:null}
       ]
    }));""")
    page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))
    for selector in ('nav [data-nav="games"]','[data-game="tower"]'):
        page.locator(selector).tap()
    expect(page.locator('[data-td-action="refineStart"][data-td-item="myth"]')).to_have_count(0)
    start = page.locator('[data-td-action="refineStart"][data-td-item="ring"]')
    start.tap()
    review = page.get_by_role('region',name='Refine gear preview')
    expect(review).to_contain_text('Rare Ring → Epic Ring')
    expect(review).to_contain_text('4 forge shards left')
    saved = "JSON.parse(localStorage.getItem('play-earn-td-campaign-v2'))"
    assert page.evaluate(saved)['shards'] == 22
    review.get_by_role('button',name='Cancel').tap()
    expect(review).to_have_count(0)
    start.tap()
    review.get_by_role('button',name='Refine · 18 shards').tap()
    result = page.evaluate(saved)
    assert result['shards'] == 4 and len(result['loot']) == 2
    assert result['loot'][0] == {'id':'ring','slot':'Ring','tier':2,'owner':'akira','protected':True}
    start.tap()
    expect(review).to_contain_text('Need 26 more forge shards')
    expect(review.get_by_role('button',name='Refine · 30 shards')).to_be_disabled()
    page.locator('[data-td-map="0"]').tap()
    assert page.evaluate('game.td.hero.loot') == 3
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: refinement spends exact shards on the same protected item.")
