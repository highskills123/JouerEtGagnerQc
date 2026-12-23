"""Mobile: wave progress, pause and shrine danger are readable as text."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH","/usr/bin/chromium"))
    page=browser.new_page(viewport={"width":360,"height":780},is_mobile=True,has_touch=True,
                          reduced_motion="reduce")
    errors=[]
    page.on("pageerror",lambda exc: errors.append(str(exc)))
    page.goto(os.getenv("SHADOW_SIEGE_URL","http://127.0.0.1:8765/"))
    for sel in ('nav [data-nav="games"]','[data-game="tower"]','[data-td-action="practice"]'):
        page.locator(sel).tap()
    phase=page.locator('#td-battle-phase')
    danger=page.locator('#td-shrine-status')
    meter=page.get_by_role('progressbar',name='Wave progress')
    expect(phase).to_have_text('Prepare · Wave 1')
    expect(meter).to_have_count(0)
    controls=page.get_by_role('group',name='Wave controls')
    expect(controls.get_by_role('button',name='Start wave 1')).to_be_visible()
    assert controls.bounding_box()['y'] < page.locator('.td-field').bounding_box()['y']
    expect(controls.get_by_role('button',name='Pause battle')).to_be_disabled()
    expect(controls.get_by_role('button',name='Battle speed 1 times')).to_be_visible()
    page.locator('[data-td-action="wave"]').tap()
    expect(phase).to_have_text('Defending · Wave 1')
    page.evaluate("""() => {
      game.td.spawnTimer=99;game.td.enemies=[];
      game.td.spawnQueue=['scout','swift','scout'];game.td.lives=3;
    }""")
    expect(meter).to_have_attribute('aria-valuenow','50')
    expect(page.locator('#td-active-count')).to_have_text('0')
    expect(page.locator('#td-incoming-count')).to_have_text('3')
    expect(page.locator('#td-wave-percent')).to_have_text('50%')
    expect(danger).to_have_text('Shrine critical')
    page.locator('[data-td-action="pause"]').tap()
    expect(phase).to_have_text('Paused · Wave 1')
    expect(meter).to_have_attribute('aria-valuenow','50')
    page.locator('[data-td-action="pause"]').tap()
    page.evaluate("game.td.spawnQueue=[]")
    expect(phase).to_have_text('Prepare · Wave 2')
    expect(meter).to_have_count(0)
    expect(page.locator('.td-wave-counts')).to_have_count(0)
    assert not errors,errors
    browser.close()
    print("Combat state, pause, critical shrine and wave progress verified in mobile Chromium.")
