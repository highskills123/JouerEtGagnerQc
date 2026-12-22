"""The landing and arcade screens feature Shadow Siege without side effects."""
import os
from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH","/usr/bin/chromium"))
    page=browser.new_page(viewport={"width":320,"height":720},is_mobile=True,has_touch=True)
    errors=[]
    page.on("pageerror", lambda e: errors.append(str(e)))
    page.goto(os.getenv("SHADOW_SIEGE_URL","http://127.0.0.1:8765/"))
    feature=page.get_by_role('region',name='Shadow Siege')
    launch=feature.get_by_role('button',name='Open Shadow Siege')
    expect(launch).to_be_in_viewport()
    assert launch.bounding_box()['height']>=44
    assert page.evaluate("() => document.documentElement.scrollWidth===window.innerWidth")
    expect(feature.get_by_text('Saved battle available')).to_have_count(0)
    expect(page.get_by_text('Demo cash balance')).to_be_visible()
    launch.tap()
    expect(page.locator('#ss-hub-title')).to_be_focused()
    assert page.evaluate("() => game.type==='tower' && game.td===null")
    page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-cell="11"]').tap()
    page.locator('nav [data-nav="home"]').tap()
    expect(feature.get_by_text('Saved battle available')).to_be_visible()
    snapshot=page.evaluate('() => ({...localStorage})')
    launch.tap()
    expect(page.locator('[data-td-action="resume"]')).to_be_visible()
    assert page.evaluate('() => ({...localStorage})')==snapshot
    nav=page.locator('nav [data-nav="games"]')
    # Hit-test rather than forcing the click: the fixed nav must stay reachable after returning from the save.
    page.wait_for_function("""() => {
        const target=document.querySelector('nav [data-nav="games"]'),rect=target.getBoundingClientRect();
        const hit=document.elementFromPoint(rect.left+rect.width/2,rect.top+rect.height/2);
        return !!hit&&target.contains(hit);
    }""")
    # This is a real touch at the verified screen position. Locator.tap may first
    # scroll a fixed-position element in Chromium 151 and move the visual viewport.
    x, y=nav.evaluate("(target) => { const r=target.getBoundingClientRect(); return [r.x+r.width/2,r.y+r.height/2]; }")
    page.touchscreen.tap(x,y)
    expect(page.locator('[data-game="tower"]')).to_have_count(1)
    assert page.locator('.gamecard').count()>=6
    page.locator('.gamecard').first.tap()
    assert page.evaluate("() => game.type!=='tower'")
    assert not errors,errors
    browser.close()
    print('Home and arcade highlight Shadow Siege; the user can choose any game or resume safely.')
