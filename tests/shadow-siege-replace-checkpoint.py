"""320px battle replacement review protects the original checkpoint."""
import os
from playwright.sync_api import expect, sync_playwright

with sync_playwright() as pw:
    browser=pw.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH","/usr/bin/chromium"))
    page=browser.new_page(viewport={"width":320,"height":720},is_mobile=True,has_touch=True)
    errors=[]
    dialogs=[]
    page.on("pageerror",lambda error: errors.append(str(error)))
    page.on("dialog",lambda dialog: (dialogs.append(dialog.message),dialog.dismiss()))
    page.goto(os.getenv("SHADOW_SIEGE_URL","http://127.0.0.1:8765/"))
    saves="""() => ['save-v1','save-backup-v1','campaign-v2']
        .map(key=>localStorage.getItem('play-earn-td-'+key))"""
    page.evaluate("""() => localStorage.setItem('play-earn-td-campaign-v2',
        '{"records":{"0:normal":{"lives":12,"stars":3,"maxLives":15}},"talents":{},"shards":30}')""")
    for selector in ('nav [data-nav="games"]','[data-game="tower"]','[data-td-map="0"]',
                     '[data-td-cell="11"]','[data-td-action="campaign"]'):
        page.locator(selector).tap()
    before=page.evaluate(saves)
    next_map=page.locator('[data-td-map="1"]')
    next_map.tap()
    panel=page.get_by_role('region',name='Start a new battle?')
    keep=panel.get_by_role('button',name='Keep current save')
    begin=panel.get_by_role('button',name='Start new battle')
    expect(panel).to_contain_text('Saved: Sakura Gate · Wave 1')
    expect(panel).to_contain_text('New: Moon District')
    expect(keep).to_be_focused()
    expect(keep).to_be_in_viewport()
    keep.tap()
    expect(next_map).to_be_focused()
    expect(panel).to_have_count(0)
    assert page.evaluate(saves)==before
    next_map.tap()
    page.evaluate("""() => {
        const k='play-earn-td-save-v1', base=TowerDefense.create(2);
        localStorage.setItem(k,TowerDefense.checkpointJSON(base));
    }""")
    latest=page.evaluate(saves)
    begin.tap()
    expect(panel).to_contain_text('The saved battle changed')
    assert page.evaluate(saves)==latest
    begin.tap()
    expect(page.locator('.td-game-head h2')).to_have_text('Moon District')
    assert page.evaluate(saves)[2]==before[2]
    page.locator('[data-td-action="campaign"]').tap()
    page.locator('[data-td-action="survival"]').tap()
    expect(panel).to_contain_text('New: Endless War')
    begin.tap()
    assert page.evaluate("() => game.td.mode==='survival'")
    assert page.evaluate(saves)[2]==before[2]
    assert not errors and not dialogs,(errors,dialogs)
    browser.close()
    print("Battle replacement is explicit, checks for a changed save, and keeps campaign progression.")
