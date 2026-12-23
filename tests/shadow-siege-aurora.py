"""New realm remains locked until the old final realm clears, with real art and checkpoint."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.auroraDrawn=false;const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage;
    ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-realm-12.svg'))window.auroraDrawn=true;return d.call(this,img,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    card=page.locator('[data-td-map="12"]')
    expect(card).to_be_disabled()
    expect(card).to_contain_text('Clear Eclipse Throne to unlock')
    page.evaluate("""()=>localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify({records:Object.fromEntries(Array.from({length:12},(_,i)=>[i+':normal',{stars:3,lives:15,maxLives:15}])),talents:{power:0,wealth:0,sanctuary:0},spent:0}))""")
    page.reload();page.locator('[data-game="tower"]').tap()
    expect(card).to_be_enabled()
    expect(card).to_contain_text('22 waves')
    expect(card).to_contain_text('Tempest King')
    card.tap()
    expect(page.locator('.td-game-head h2')).to_have_text('Aurora Observatory')
    expect(page.locator('#td-gold')).to_have_text('670')
    expect(page.locator('#td-wave')).to_have_text('0/22')
    page.wait_for_function('()=>window.auroraDrawn')
    page.locator('[data-td-cell="23"]').tap()
    page.locator('[data-td-action="campaign"]').tap()
    page.locator('[data-td-action="resume"]').tap()
    assert page.evaluate('()=>game.td.map===12&&game.td.towers[0].cell===23')
    assert not errors,errors
    b.close()
    print('Aurora Observatory unlock, actual original landscape, route formation and checkpoint verified.')
