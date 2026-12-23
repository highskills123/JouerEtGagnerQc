"""Native app lifecycle and browser visibility combine without automatic resume."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    page.locator('[data-game="tower"]').tap()
    page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-cell="11"]').tap()
    before=page.evaluate('()=>({...localStorage})')
    page.locator('[data-td-action="wave"]').tap()
    page.evaluate('()=>jgNativeLifecycle(true)')
    snapshot=page.evaluate('()=>({elapsed:game.td.elapsed,gold:game.td.gold,lives:game.td.lives})')
    page.wait_for_timeout(250)
    assert page.evaluate('()=>({elapsed:game.td.elapsed,gold:game.td.gold,lives:game.td.lives})')==snapshot
    # DOM visibility returning first must not resume while native remains away.
    page.evaluate('()=>document.dispatchEvent(new Event("visibilitychange"))')
    assert page.evaluate('()=>game.td.paused')
    page.evaluate('()=>jgNativeLifecycle(false)')
    resume=page.get_by_role('button',name='Resume wave')
    expect(resume).to_be_visible()
    page.wait_for_timeout(200)
    assert page.evaluate('()=>game.td.elapsed')==snapshot['elapsed']
    resume.tap()
    page.wait_for_function('elapsed=>game.td.elapsed>elapsed',arg=snapshot['elapsed'])
    # A resumed native event must cover an absent/delayed away notification.
    page.evaluate('()=>jgNativeLifecycle(false,true)')
    expect(resume).to_be_visible()
    resume.tap()
    page.locator('[data-td-action="pause"]').tap()
    page.evaluate('()=>{jgNativeLifecycle(true);jgNativeLifecycle(false)}')
    expect(page.locator('#td-paused')).to_be_visible()
    expect(resume).to_have_count(0)
    assert page.evaluate('()=>({...localStorage})')==before
    assert not errors,errors
    b.close()
    print('Native lifecycle alone pauses battle, needs explicit resume and keeps checkpoint/manual pause.')
