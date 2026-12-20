"""Mobile smoke: recommended upgrades are previewed, atomic and don't move other heroes' gear."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    page = browser.new_page(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True)
    errors = []
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.add_init_script("""localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify({
       records:{},talents:{},shards:17,loot:[
        {id:'old',slot:'Ring',tier:0,owner:'akira'},
        {id:'better',slot:'Ring',tier:2,owner:null},
        {id:'another',slot:'Ring',tier:4,owner:'yuki'},
        {id:'armor',slot:'Armor',tier:1,owner:null}
       ]
    }));""")
    page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))
    for selector in ('nav [data-nav="games"]','[data-game="tower"]','[data-td-action="gearSuggest"]'):
        page.locator(selector).tap()
    quote = page.get_by_role('region',name='Gear upgrade suggestions')
    expect(quote).to_contain_text('+4 power')
    expect(quote).to_contain_text('Ring: Common → Epic')
    saved = "JSON.parse(localStorage.getItem('play-earn-td-campaign-v2'))"
    assert page.evaluate(saved)['loot'][0]['owner'] == 'akira'
    page.locator('[data-td-action="gearSuggestCancel"]').tap()
    expect(quote).to_have_count(0)
    page.locator('[data-td-action="gearSuggest"]').tap()
    page.locator('[data-td-action="gearSuggestApply"]').tap()
    result = page.evaluate(saved)
    assert [item['owner'] for item in result['loot']] == [None,'akira','yuki','akira']
    assert result['shards'] == 17
    expect(page.locator('[data-td-action="gearSuggest"]')).to_be_disabled()
    page.locator('[data-td-map="0"]').tap()
    assert page.evaluate('game.td.hero.loot') == 5
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: suggested gear applied without spending shards or moving another hero's items.")
