"""Hero move preview counts occupied relay platforms and is read-only until tap."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.evaluate("""()=>{localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify({records:Object.fromEntries(Array.from({length:13},(_,i)=>[i+':normal',{stars:3,lives:15,maxLives:15}])),talents:{power:0,wealth:0,sanctuary:0},spent:0}));render()}""")
    page.locator('[data-td-hero="sora"]').tap();page.locator('[data-td-map="13"]').tap()
    page.locator('[data-td-action="moveHero"]').tap();page.locator('[data-td-cell="22"]').tap()
    for cell in [23,46,75]:page.locator(f'[data-td-cell="{cell}"]').tap()
    before=page.evaluate("localStorage.getItem('play-earn-td-save-v1')")
    expect(page.locator('#td-hero-relays')).to_contain_text('1')
    page.locator('[data-td-action="moveHero"]').tap()
    cell=page.locator('[data-td-cell="55"]')
    expect(cell).to_have_accessible_name('Build tile at 6, 6 · 2 powered relays')
    expect(cell.locator('.td-hero-relay-tile')).to_have_text('⚙2')
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==before
    assert page.evaluate('game.td.hero.cell')==22
    cell.tap();expect(page.locator('#td-hero-relays')).to_contain_text('2')
    assert page.evaluate('game.td.hero.cell')==55
    assert not errors,errors
    b.close()
    print('Relay move preview counts occupied platforms, preserves checkpoint, and shows real active relays.')
