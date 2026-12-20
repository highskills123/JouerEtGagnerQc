"""Canvas markers share a row without overlap, including in calm mode."""
import os
from playwright.sync_api import expect, sync_playwright
with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH","/usr/bin/chromium"))
    page=browser.new_page(viewport={"width":390,"height":844},is_mobile=True,has_touch=True,reduced_motion="reduce")
    errors=[]
    page.on("pageerror",lambda exc:errors.append(str(exc)))
    page.add_init_script("""window.marks=[];
    const proto=CanvasRenderingContext2D.prototype,text=proto.fillText,clear=proto.clearRect;
    proto.clearRect=function(...a){if(this.canvas.id==='td-canvas')marks=[];return clear.apply(this,a);};
    proto.fillText=function(symbol,x,y,...a){if(this.canvas.id==='td-canvas'&&['✦','◇','ϟ','▲','≋'].includes(symbol))marks.push({symbol,x,y});return text.call(this,symbol,x,y,...a);};""")
    page.goto(os.getenv("SHADOW_SIEGE_URL","http://127.0.0.1:8765/"))
    for sel in ('nav [data-nav="games"]','[data-game="tower"]','[data-td-action="practice"]'):
        page.locator(sel).tap()
    legend=page.locator('.td-enemy-legend')
    legend.locator('summary').tap()
    expect(legend.get_by_text('Storm mark')).to_be_visible()
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""() => {
      const s=game.td;s.spawnTimer=99;s.hero.cooldown=99;
      s.enemies=[{id:91,type:'scout',hp:100,maxHp:100,progress:0,freeze:5,slow:5,
                   frostSigil:true,dragonEmber:5,burn:5,burnDps:0,stormMark:5}];
    }""")
    page.wait_for_function("() => ['✦','◇','ϟ'].every(x=>marks.some(m=>m.symbol===x))")
    xs=page.evaluate("['✦','◇','ϟ'].map(x=>marks.find(m=>m.symbol===x).x)")
    assert xs==sorted(xs) and min(b-a for a,b in zip(xs,xs[1:]))>=18
    assert min(xs)>8
    page.evaluate("Object.assign(game.td.enemies[0],{dragonEmber:0,freeze:0,frostSigil:false,stormMark:0})")
    page.wait_for_function("() => ['▲','≋'].every(x=>marks.some(m=>m.symbol===x)) && !marks.some(m=>m.symbol==='ϟ')")
    assert not errors,errors
    browser.close()
    print('Simultaneous marks are spaced and change as the active effects change.')
