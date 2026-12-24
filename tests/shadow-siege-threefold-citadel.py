"""25th realm unlock, original art, real deployment, forecast and save restore."""
import os,json
from pathlib import Path
from playwright.sync_api import expect,sync_playwright
seed=json.loads(Path(__file__).with_name('fixtures').joinpath('shadow-siege-v420-campaign.json').read_text())['campaign']
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""const c=CanvasRenderingContext2D.prototype,d=c.drawImage;c.drawImage=function(img,...args){if(img?.src?.endsWith('/td-realm-24.svg'))window.abyssRealmDrawn=true;return d.call(this,img,...args)}""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    card=page.locator('[data-td-map="24"]');expect(card).to_be_disabled();expect(card).to_contain_text('Clear Opal Cathedral to unlock')
    page.evaluate('c=>localStorage.setItem("play-earn-td-campaign-v2",JSON.stringify(c))',seed)
    page.reload();page.locator('[data-game="tower"]').tap()
    expect(card).to_be_enabled();expect(card).to_contain_text('46 waves');expect(card).to_contain_text('Prism Oracle')
    card.tap();expect(page.locator('.td-game-head h2')).to_have_text('Threefold Citadel')
    expect(page.locator('#td-wave')).to_have_text('0/46');page.wait_for_function('()=>window.abyssRealmDrawn')
    page.locator('[data-td-type="opalspear"]').tap();page.locator('[data-td-cell="22"]').tap()
    expect(page.locator('.td-upgrade h3')).to_contain_text('Opal Spear')
    page.locator('[data-td-action="campaign"]').tap();page.locator('[data-td-action="resume"]').tap()
    assert page.evaluate('()=>game.td.map===24&&game.td.towers[0].cell===22&&game.td.towers[0].type==="opalspear"')
    assert not errors,errors
    b.close()
    print('Threefold Citadel original art, unlock, actual new guardian, boss forecast and restored formation verified.')
