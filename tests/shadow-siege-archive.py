"""Fifteenth realm unlock, original landscape, checkpoint and old achievement."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.archiveDrawn=false;const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage;
    ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-realm-14.svg'))window.archiveDrawn=true;return d.call(this,img,...args)};""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    card=page.locator('[data-td-map="14"]');expect(card).to_be_disabled()
    expect(card).to_contain_text('Clear Clockwork Bastion to unlock')
    page.evaluate("""()=>localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify({records:Object.fromEntries(Array.from({length:14},(_,i)=>[i+':normal',{stars:3,lives:15,maxLives:15}])),talents:{power:0,wealth:0,sanctuary:0},spent:0}))""")
    page.reload();page.locator('[data-game="tower"]').tap();expect(card).to_be_enabled()
    expect(card).to_contain_text('26 waves');card.tap()
    expect(page.locator('.td-game-head h2')).to_have_text('Celestial Archive')
    expect(page.locator('#td-gold')).to_have_text('760');expect(page.locator('#td-wave')).to_have_text('0/26')
    page.wait_for_function('()=>window.archiveDrawn')
    page.locator('[data-td-cell="13"]').tap();page.locator('[data-td-action="campaign"]').tap();page.locator('[data-td-action="resume"]').tap()
    assert page.evaluate('()=>game.td.map===14&&game.td.towers[0].cell===13')
    page.locator('.tabbar [data-nav="profile"]').tap();page.get_by_role('region',name='Arcade & cosmetics').get_by_role('button',name='View').tap()
    region=page.get_by_role('region',name='Shadow Siege achievements')
    expect(region.locator('.achievement').filter(has_text='Clockwork Conqueror')).to_contain_text('✓ Earned')
    expect(region.locator('.achievement').filter(has_text='Archive Defender')).to_contain_text('Locked')
    assert not errors,errors
    b.close()
    print('Celestial Archive real unlock, original art, formation, old achievement retained.')
