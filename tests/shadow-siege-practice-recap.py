"""Mobile: display the waves actually played, including a shrine collapse."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH","/usr/bin/chromium"))
    page=browser.new_page(viewport={"width":390,"height":844},is_mobile=True,has_touch=True)
    errors=[]
    page.on("pageerror",lambda exc: errors.append(str(exc)))
    page.goto(os.getenv("SHADOW_SIEGE_URL","http://127.0.0.1:8765/"))
    for sel in ('nav [data-nav="games"]','[data-game="tower"]','[data-td-action="practice"]'):
        page.locator(sel).tap()
    page.evaluate("""() => {
        const td=game.td,engine=TowerDefense;
        engine.startWave(td);td.spawnQueue=[];
        td.enemies=[{id:1,type:'scout',hp:0,maxHp:100,progress:1}];
        engine.step(td,.025);
        engine.startWave(td);td.spawnQueue=[];
        td.enemies=Array.from({length:td.lives},(_,i)=>({
          id:i,type:'scout',hp:100,maxHp:100,progress:td.path.length-1
        }));
        engine.step(td,.025);
    }""")
    report=page.locator('.td-practice-recap li')
    expect(report).to_have_count(2)
    expect(report.nth(0)).to_contain_text('Wave 1 · Cleared')
    expect(report.nth(0)).to_contain_text('+60 combat gold')
    expect(report.nth(1)).to_contain_text('Wave 2 · Shrine fell')
    expect(report.nth(1)).to_contain_text('15 lives lost')
    page.locator('.td-result [data-td-action="practice"]').tap()
    assert page.evaluate("game.td.practiceReports.length") == 0
    assert not errors,errors
    browser.close()
    print("Practice recap displays only played waves and resets on retry.")
