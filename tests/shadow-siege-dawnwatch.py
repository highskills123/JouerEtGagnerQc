"""Dawnwatch unlock after Prismforge, original landscape, actual waves and checkpoint."""
import os,json
from pathlib import Path
from playwright.sync_api import expect,sync_playwright
seed=json.loads(Path(__file__).with_name('fixtures').joinpath('shadow-siege-v280-campaign.json').read_text())['campaign']
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script('''window.dawnDrawn=false;const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage;ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-realm-18.svg'))window.dawnDrawn=true;return d.call(this,img,...args)};''')
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    card=page.locator('[data-td-map="18"]');expect(card).to_be_disabled()
    expect(card).to_contain_text('Clear Prismforge Bastion to unlock')
    seed['records']['17:normal']={'lives':15,'maxLives':15,'stars':3}
    page.evaluate("(c)=>localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify(c))",seed)
    page.reload();page.locator('[data-game="tower"]').tap();expect(card).to_be_enabled();expect(card).to_contain_text('34 waves');card.tap()
    expect(page.locator('.td-game-head h2')).to_have_text('Dawnwatch Keep')
    expect(page.locator('#td-wave')).to_have_text('0/34');page.wait_for_function('()=>window.dawnDrawn')
    page.locator('[data-td-type="gate"]').tap();page.locator('[data-td-cell="28"]').tap()
    expect(page.locator('.td-upgrade h3')).to_contain_text('Gate Sentinel')
    page.locator('[data-td-action="campaign"]').tap();page.locator('[data-td-action="resume"]').tap()
    assert page.evaluate('()=>game.td.map===18&&game.td.towers[0].cell===28')
    assert page.evaluate('()=>TowerDefense.waveQueue(34,18).includes("ram")')
    assert not errors,errors
    b.close()
    print('Dawnwatch original landscape, locked-unlocked realm, real unit and checkpoint verified.')
