"""The mobile save can recover corrupted data but cannot revive a finished battle."""
import json
import os
from playwright.sync_api import expect, sync_playwright
with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH","/usr/bin/chromium"))
    page=browser.new_page(viewport={"width":390,"height":844},is_mobile=True,has_touch=True)
    errors=[]
    page.on("pageerror",lambda exc:errors.append(str(exc)))
    page.goto(os.getenv("SHADOW_SIEGE_URL","http://127.0.0.1:8765/"))
    def tower():
        for sel in ('nav [data-nav="games"]','[data-game="tower"]'):
            page.locator(sel).tap()
    main='play-earn-td-save-v1'
    key='play-earn-td-save-backup-v1'
    def get(k):
        return page.evaluate("k=>localStorage.getItem(k)",k)
    def set_value(k,v):
        page.evaluate("([k,v])=>localStorage.setItem(k,v)",[k,v])
    tower()
    page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-cell="11"]').tap()
    copy=get(key)
    assert copy and get(main)==copy
    set_value(main,'{"torn":')
    page.reload()
    tower()
    resume=page.locator('[data-td-action="resume"]')
    expect(resume).to_contain_text('Resume backup: Sakura Gate')
    expect(page.get_by_role('region', name='Saved battle details')).to_contain_text('The main save could not be read')
    assert get(main)=='{"torn":'
    invalid=json.loads(copy)
    invalid["towers"][0]["type"]="unknown"
    set_value(main,json.dumps(invalid))
    page.reload()
    tower()
    expect(resume).to_contain_text('Resume backup: Sakura Gate')
    page.locator('[data-td-action="practice"]').tap()
    assert get(key)==copy
    page.locator('.td-game [data-td-action="campaign"]').tap()
    resume.tap()
    expect(page.locator('#td-notice')).to_contain_text('Backup restored')
    assert page.evaluate('game.td.towers[0].cell')==11
    assert get(main)==copy
    page.evaluate("Object.assign(game.td,{phase:'lost',lives:0,wave:1})")
    expect(page.locator('.td-result')).to_be_visible()
    assert get(main) is None and get(key) is None
    set_value(key,copy)  # stale copy if a cleanup of the secondary key failed
    page.locator('.td-result [data-td-action="campaign"]').tap()
    expect(resume).to_have_count(0)
    set_value(main,'null')  # fallback clear when deletion is unavailable
    page.reload()
    tower()
    expect(resume).to_have_count(0)
    assert not errors,errors
    browser.close()
    print("Backup restores a corrupt checkpoint, skips practice and cannot revive a finished game.")
