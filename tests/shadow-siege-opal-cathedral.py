"""24th realm unlock, original art, real deployment, forecast and save restore."""
import os,json
from pathlib import Path
from playwright.sync_api import expect,sync_playwright
seed=json.loads(Path(__file__).with_name('fixtures').joinpath('shadow-siege-v400-campaign.json').read_text())['campaign']
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""const c=CanvasRenderingContext2D.prototype,d=c.drawImage;c.drawImage=function(img,...args){if(img?.src?.endsWith('/td-realm-23.svg'))window.abyssRealmDrawn=true;return d.call(this,img,...args)}""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    card=page.locator('[data-td-map="23"]');expect(card).to_be_disabled();expect(card).to_contain_text('Clear Coral Sanctum to unlock')
    page.evaluate('c=>localStorage.setItem("play-earn-td-campaign-v2",JSON.stringify(c))',seed)
    page.reload();page.locator('[data-game="tower"]').tap()
    expect(card).to_be_enabled();expect(card).to_contain_text('44 waves');expect(card).to_contain_text('Opal Sphinx')
    card.tap();expect(page.locator('.td-game-head h2')).to_have_text('Opal Cathedral')
    expect(page.locator('#td-wave')).to_have_text('0/44');page.wait_for_function('()=>window.abyssRealmDrawn')
    page.locator('[data-td-type="etcher"]').tap();page.locator('[data-td-cell="22"]').tap()
    expect(page.locator('.td-upgrade h3')).to_contain_text('Moon Etcher')
    page.locator('[data-td-action="campaign"]').tap();page.locator('[data-td-action="resume"]').tap()
    assert page.evaluate('()=>game.td.map===23&&game.td.towers[0].cell===22&&game.td.towers[0].type==="etcher"')
    assert not errors,errors
    b.close()
    print('Opal Cathedral original art, unlock, actual new guardian, boss forecast and restored formation verified.')
