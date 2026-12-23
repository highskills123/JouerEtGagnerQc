"""Test priority buttons, tactical shots, and resume via the mobile entry point."""
import os
from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH","/usr/bin/chromium"))
    page=browser.new_page(viewport={"width":320,"height":720},is_mobile=True,has_touch=True)
    errors=[]
    page.on("pageerror",lambda error:errors.append(str(error)))
    page.goto(os.getenv("SHADOW_SIEGE_URL","http://127.0.0.1:8765/"))
    page.locator('nav [data-nav="games"]').tap()
    page.locator('[data-game="tower"]').tap()
    page.locator('[data-td-map="0"]').tap()
    tower=page.locator('[data-td-cell="11"]')
    tower.tap()
    group=page.get_by_role("group",name="Target priority")
    buttons=group.get_by_role("button")
    assert buttons.count()==7
    expect(group.get_by_role('button',name='Support foes',exact=True)).to_be_visible()
    bounds=[button.bounding_box() for button in buttons.all()]
    assert all(r and r['height']>=44 and r['width']>=44 for r in bounds),bounds
    assert len({round(r['y']) for r in bounds})==3,bounds
    assert page.evaluate("() => document.documentElement.scrollWidth === window.innerWidth")
    strong=group.get_by_role("button",name="Strong",exact=True)
    strong.focus()
    strong.press('Enter')
    expect(strong).to_be_focused()
    expect(strong).to_have_attribute("aria-pressed","true")
    group.get_by_role("button",name="Healers",exact=True).tap()
    expect(group.get_by_role("button",name="Healers",exact=True)).to_have_attribute("aria-pressed","true")
    expect(group.locator(".td-target-help")).to_contain_text("healers in range first")
    expect(group.get_by_role("button",name="Healers",exact=True)).to_be_focused()
    expect(group.get_by_role("button",name="Healers",exact=True)).to_have_accessible_description("Attack healers in range first, otherwise target the enemy closest to the shrine.")
    page.locator('[data-td-action="campaign"]').tap()
    page.locator('[data-td-action="resume"]').tap()
    tower.tap()
    expect(group.get_by_role("button",name="Healers",exact=True)).to_have_attribute("aria-pressed","true")
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate("""() => {
        const s=game.td,make=(id,type,progress)=>({id,type,progress,hp:1000,maxHp:1000,shield:0,phase:0,healCd:99});
        s.hero.cooldown=99;s.spawnTimer=99;s.towers[0].cooldown=0;
        s.enemies=[make(70,'scout',1.85),make(71,'healer',.5)];
    }""")
    for _ in range(30):
        hp=page.evaluate("() => game.td.enemies.map(e=>e.hp)")
        if len(hp)==2 and hp[1]<1000:
            break
        page.wait_for_timeout(30)
    else:
        raise AssertionError(hp)
    assert hp[0]==1000, hp
    assert not errors, errors
    browser.close()
    print("Mobile Chromium: healers-first control, checkpoint, and tactical shot passed.")
