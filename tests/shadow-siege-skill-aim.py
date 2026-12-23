"""Mobile smoke: aim at a group, miss safely, then cast once."""
import os
from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH","/usr/bin/chromium"))
    page=browser.new_page(viewport={"width":390,"height":844})
    errors=[]
    page.on("pageerror",lambda err:errors.append(str(err)))
    page.add_init_script("""window.skillMarks=0;
        const fill=CanvasRenderingContext2D.prototype.fillRect;
        CanvasRenderingContext2D.prototype.fillRect=function(x,y,w,h){
            if(w===52&&h===52)window.skillMarks++;
            return fill.call(this,x,y,w,h);
        };""")
    page.goto(os.getenv("SHADOW_SIEGE_URL","http://127.0.0.1:8765/"))
    page.locator('nav [data-nav="games"]').click()
    page.locator('[data-game="tower"]').click()
    page.locator('[data-td-map="0"]').click()
    page.locator('[data-td-action="wave"]').click()
    page.evaluate("""() => {
        const s=game.td;s.spawnTimer=90;s.hero.cooldown=90;
        s.enemies=[.2,.7].map((progress,id)=>({id,type:'scout',progress,hp:1000,maxHp:1000,slow:99,freeze:99}));
    }""")
    page.locator('#td-skill').click()
    for _ in range(20):
        if page.evaluate("() => window.skillMarks")>0: break
        page.wait_for_timeout(35)
    else: raise AssertionError("No impact zones drawn")
    page.locator('[data-td-cell="79"]').click()
    expect(page.locator('#td-notice')).to_have_text('Target a group of enemies.')
    assert page.evaluate("() => game.td.hero.skillCd")==0
    cell=page.evaluate("""()=>{const s=game.td,TD=TowerDefense,valid=[...TD.heroSkillArea(s)].map((n,i)=>({n,i})).filter(x=>x.n===2);return valid.sort((a,b)=>{const d=c=>Math.max(...s.enemies.map(e=>Math.hypot(TD.xy(c).x-TD.point(s,e).x,TD.xy(c).y-TD.point(s,e).y)));return d(a.i)-d(b.i)})[0].i}""")
    page.locator(f'[data-td-cell="{cell}"]').click()
    expect(page.locator('#td-notice')).to_contain_text('unleashed')
    assert page.evaluate("() => game.td.enemies.every(e=>e.hp<1000)&&game.td.hero.skillCd>0")
    expect(page.locator('#td-skill')).to_be_disabled()
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: aiming overlay, safe miss, and group cast passed.")
