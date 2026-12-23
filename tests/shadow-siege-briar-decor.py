"""Briar Garden uses distinct royal mosaic and garden details, with an unchanged route."""
import os,json
from pathlib import Path
from playwright.sync_api import expect,sync_playwright
seed=json.loads(Path(__file__).with_name('fixtures').joinpath('shadow-siege-v340-campaign.json').read_text())['campaign']
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':390,'height':844},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.add_init_script("""window.briarPaints={hedge:0,planter:0,crown:0};const c=CanvasRenderingContext2D.prototype,f=c.fill;c.fill=function(...a){const v=this.fillStyle;if(v==='#709a62')window.briarPaints.hedge++;if(v==='#897e61')window.briarPaints.planter++;if(v==='#dfd5a2')window.briarPaints.crown++;return f.apply(this,a)}""")
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.evaluate("seed=>localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify(seed))",seed);page.reload()
    page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="20"]').tap()
    page.wait_for_function('()=>Object.values(window.briarPaints).every(x=>x>0)')
    expect(page.locator('#td-canvas')).to_be_in_viewport()
    assert page.evaluate('()=>game.td.path.length===25&&game.td.pathSet.size===25&&game.td.towers.length===0&&game.td.gold===1150')
    assert not errors,errors
    b.close()
    print('Actual Briar garden hedge, planters and crown mosaics rendered; route and deployment unchanged.')
