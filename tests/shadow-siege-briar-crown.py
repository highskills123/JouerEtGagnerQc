"""21st realm unlock, original landscape, terrain, boss forecast and persisted formation."""
import os,json
from pathlib import Path
from playwright.sync_api import expect,sync_playwright
seed=json.loads(Path(__file__).with_name('fixtures').joinpath('shadow-siege-v330-campaign.json').read_text())['campaign']
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""const c=CanvasRenderingContext2D.prototype,d=c.drawImage;c.drawImage=function(img,...args){if(img?.src?.endsWith('/td-realm-20.svg'))window.briarRealmDrawn=true;return d.call(this,img,...args)}""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    card=page.locator('[data-td-map="20"]');expect(card).to_be_disabled();expect(card).to_contain_text('Clear Lunarglass Observatory to unlock')
    page.evaluate('c=>localStorage.setItem("play-earn-td-campaign-v2",JSON.stringify(c))',seed)
    page.reload();page.locator('[data-game="tower"]').tap();expect(card).to_be_enabled();expect(card).to_contain_text('38 waves')
    expect(card).to_contain_text('Briar Queen');card.tap()
    expect(page.locator('.td-game-head h2')).to_have_text('Briar Crown Garden');expect(page.locator('#td-wave')).to_have_text('0/38')
    page.wait_for_function('()=>window.briarRealmDrawn')
    page.locator('[data-td-type="hunter"]').tap();page.locator('[data-td-cell="24"]').tap();expect(page.locator('.td-upgrade h3')).to_contain_text('Verdant Hunter')
    expect(page.get_by_role('button',name='Support foes')).to_have_attribute('aria-pressed','true')
    page.locator('[data-td-action="campaign"]').tap();page.locator('[data-td-action="resume"]').tap()
    assert page.evaluate('()=>game.td.map===20&&game.td.towers[0].cell===24&&game.td.towers[0].target==="support"')
    assert not errors,errors
    b.close()
    print('Briar Crown Garden unlock, original art, actual Guardian placement, boss forecast and checkpoint verified.')
