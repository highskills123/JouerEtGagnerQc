"""Prismforge unlock with old campaign, original art, purchase and checkpoint."""
import os,json
from pathlib import Path
from playwright.sync_api import expect,sync_playwright
seed=json.loads(Path(__file__).with_name('fixtures').joinpath('shadow-siege-v270-campaign.json').read_text())['campaign']
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script('''window.prismforgeDrawn=false;const ctx=CanvasRenderingContext2D.prototype,d=ctx.drawImage;ctx.drawImage=function(img,...args){if(img.src?.endsWith('/td-realm-17.svg'))window.prismforgeDrawn=true;return d.call(this,img,...args)};''')
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    card=page.locator('[data-td-map="17"]');expect(card).to_be_disabled()
    expect(card).to_contain_text('Clear Emberglass Palace to unlock')
    page.evaluate("(c)=>localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify(c))",seed)
    page.reload();page.locator('[data-game="tower"]').tap();expect(card).to_be_enabled()
    expect(card).to_contain_text('32 waves');card.tap()
    expect(page.locator('.td-game-head h2')).to_have_text('Prismforge Bastion')
    expect(page.locator('#td-wave')).to_have_text('0/32');page.wait_for_function('()=>window.prismforgeDrawn')
    page.locator('[data-td-type="obsidian"]').tap();page.locator('[data-td-cell="24"]').tap()
    expect(page.locator('.td-upgrade h3')).to_contain_text('Obsidian Needle')
    page.locator('[data-td-action="campaign"]').tap();page.locator('[data-td-action="resume"]').tap()
    assert page.evaluate('()=>game.td.map===17&&game.td.towers[0].cell===24')
    assert not errors,errors
    b.close()
    print('Prismforge actual unlock from V270 campaign, original landscape, placement and checkpoint verified.')
