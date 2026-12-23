"""20th realm unlocks after Dawnwatch; original artwork and checkpoint play correctly."""
import os,json
from pathlib import Path
from playwright.sync_api import expect,sync_playwright
seed=json.loads(Path(__file__).with_name('fixtures').joinpath('shadow-siege-v300-campaign.json').read_text())['campaign']
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script('''window.lunarRealmDrawn=false;const c=CanvasRenderingContext2D.prototype,d=c.drawImage;c.drawImage=function(img,...args){if(img.src?.endsWith('/td-realm-19.svg'))window.lunarRealmDrawn=true;return d.call(this,img,...args)};''')
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    card=page.locator('[data-td-map="19"]');expect(card).to_be_disabled();expect(card).to_contain_text('Clear Dawnwatch Keep to unlock')
    page.evaluate("(c)=>localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify(c))",seed)
    page.reload();page.locator('[data-game="tower"]').tap();expect(card).to_be_enabled();expect(card).to_contain_text('36 waves');card.tap()
    expect(page.locator('.td-game-head h2')).to_have_text('Lunarglass Observatory');expect(page.locator('#td-wave')).to_have_text('0/36');page.wait_for_function('()=>window.lunarRealmDrawn')
    page.locator('[data-td-type="beacon"]').tap();page.locator('[data-td-cell="23"]').tap();expect(page.locator('.td-upgrade h3')).to_contain_text('Moon Beacon')
    page.locator('[data-td-action="campaign"]').tap();page.locator('[data-td-action="resume"]').tap()
    assert page.evaluate('()=>game.td.map===19&&game.td.towers[0].cell===23')
    assert not errors,errors
    b.close()
    print('Lunarglass realm unlock, unique landscape, real beacon placement and checkpoint verified.')
