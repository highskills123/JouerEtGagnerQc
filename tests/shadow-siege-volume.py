"""Mobile volume presets update the Web Audio gain and do not unmute."""
import os
from playwright.sync_api import expect, sync_playwright
with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH","/usr/bin/chromium"))
    page=browser.new_page(viewport={"width":320,"height":720},is_mobile=True,has_touch=True)
    errors=[]
    page.on("pageerror",lambda exc:errors.append(str(exc)))
    page.add_init_script("""window.gains=[];window.gainTargets=[];
    const set=AudioParam.prototype.setTargetAtTime;
    AudioParam.prototype.setTargetAtTime=function(...args){if(this===gains[0])gainTargets.push(args[0]);return set.apply(this,args);};
    const create=AudioContext.prototype.createGain;
    AudioContext.prototype.createGain=function(){const node=create.call(this);window.gains.push(node.gain);return node;};""")
    page.goto(os.getenv("SHADOW_SIEGE_URL","http://127.0.0.1:8765/"))
    def tower():
        for sel in ('nav [data-nav="games"]','[data-game="tower"]'):
            page.locator(sel).tap()
    tower()
    button=page.get_by_role('button',name='Battle sound')
    soft=page.locator('[data-td-volume="soft"]')
    high=page.locator('[data-td-volume="high"]')
    soft.tap()
    expect(button).to_have_attribute('aria-pressed','false')
    expect(soft).to_have_attribute('aria-pressed','true')
    assert page.evaluate('gains.length')==0
    button.tap()
    assert page.evaluate('gains[0]?.value')==.25
    high.tap()
    assert page.evaluate('gainTargets')==[1]
    button.tap()
    page.reload()
    tower()
    expect(high).to_have_attribute('aria-pressed','true')
    expect(button).to_have_attribute('aria-pressed','false')
    assert page.evaluate('gains.length')==0
    assert not errors,errors
    browser.close()
    print("Volume changes live gain and survives reload independently from mute.")
