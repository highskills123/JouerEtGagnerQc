"""Fourteenth realm remains locked until Aurora is cleared; artwork and checkpoint."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.clockworkDrawn=false;const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage;
    ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-realm-13.svg'))window.clockworkDrawn=true;return d.call(this,img,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    card=page.locator('[data-td-map="13"]')
    expect(card).to_be_disabled();expect(card).to_contain_text('Clear Aurora Observatory to unlock')
    page.evaluate("""()=>localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify({records:Object.fromEntries(Array.from({length:13},(_,i)=>[i+':normal',{stars:3,lives:15,maxLives:15}])),talents:{power:0,wealth:0,sanctuary:0},spent:0}))""")
    page.reload();page.locator('[data-game="tower"]').tap();expect(card).to_be_enabled()
    expect(card).to_contain_text('24 waves');expect(card).to_contain_text('Jade Sovereign')
    card.tap();expect(page.locator('.td-game-head h2')).to_have_text('Clockwork Bastion')
    expect(page.locator('#td-gold')).to_have_text('720');expect(page.locator('#td-wave')).to_have_text('0/24')
    page.wait_for_function('()=>window.clockworkDrawn')
    page.locator('[data-td-cell="23"]').tap()
    page.locator('[data-td-action="campaign"]').tap();page.locator('[data-td-action="resume"]').tap()
    assert page.evaluate('()=>game.td.map===13&&game.td.towers[0].cell===23')
    page.locator('.tabbar [data-nav="profile"]').tap();page.get_by_role('region',name='Arcade & cosmetics').get_by_role('button',name='View').tap()
    region=page.get_by_role('region',name='Shadow Siege achievements')
    expect(region.locator('.achievement').filter(has_text='Beyond Eclipse')).to_contain_text('✓ Earned')
    expect(region.locator('.achievement').filter(has_text='Clockwork Conqueror')).to_contain_text('Locked')
    assert not errors,errors
    b.close()
    print('Clockwork realm unlock, artwork, checkpoint and preservation of original achievement verified.')
