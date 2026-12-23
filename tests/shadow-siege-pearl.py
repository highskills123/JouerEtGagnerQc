"""Pearl Sentinel real roster art, purchase and range protection against Coral Siren."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-action="survival"]').tap()
    page.evaluate('()=>{game.td.gold=650;render()}')
    card=page.locator('[data-td-type="pearl"]');expect(card).to_contain_text('Pearl Sentinel');expect(card.locator('.td-unit-atlas')).to_have_count(1)
    assert page.evaluate("""async()=>{const i=new Image();i.src='art/td-guardian-atlas.svg';await i.decode();return i.naturalHeight===1920&&i.naturalWidth===192}""")
    page.locator('[data-td-type="spirit"]').tap();page.locator('[data-td-cell="11"]').tap()
    card.tap();page.locator('[data-td-cell="12"]').tap();expect(page.locator('#td-gold')).to_have_text('375')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""()=>{const s=game.td;s.enemies=[{id:100,type:'siren',hp:500,maxHp:500,progress:1}];s.spawnQueue=[];s.paused=true;render()}""")
    page.locator('[data-td-cell="11"]').tap();expect(page.locator('#td-pearl-status')).to_be_visible();expect(page.locator('#td-siren-status')).to_be_hidden();expect(page.locator('#td-selected-range')).to_have_text('2.6 RNG')
    page.evaluate('()=>game.td.towers.find(t=>t.type==="pearl").timeLock=2')
    expect(page.locator('#td-pearl-status')).to_be_hidden();expect(page.locator('#td-siren-status')).to_be_visible();expect(page.locator('#td-selected-range')).to_have_text('2.0 RNG')
    page.evaluate('()=>game.td.towers.find(t=>t.type==="pearl").timeLock=0')
    expect(page.locator('#td-siren-status')).to_be_hidden();expect(page.locator('#td-pearl-status')).to_be_visible()
    assert not errors,errors
    b.close()
    print('Pearl Sentinel art, real purchase, protection and disabled time-lock aura verified.')
