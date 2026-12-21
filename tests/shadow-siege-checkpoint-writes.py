"""Unchanged UI does not write a checkpoint; changed data retries after failed storage."""
import os
from playwright.sync_api import expect, sync_playwright
with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH","/usr/bin/chromium"))
    page=browser.new_page(viewport={"width":390,"height":844},is_mobile=True,has_touch=True)
    errors=[]
    page.on("pageerror",lambda exc:errors.append(str(exc)))
    page.add_init_script("""window.writes=0;window.failSave=false;window.failBackup=false;
    const set=Storage.prototype.setItem;
    Storage.prototype.setItem=function(k,v){
      if(k==='play-earn-td-save-v1'){
       if(failSave)throw new DOMException('fixture', 'QuotaExceededError');
       writes++;
      }
      if(k==='play-earn-td-save-backup-v1'&&failBackup)throw new DOMException('fixture', 'QuotaExceededError');
      return set.call(this,k,v);
    };""")
    page.goto(os.getenv("SHADOW_SIEGE_URL","http://127.0.0.1:8765/"))
    def tower():
        for sel in ('nav [data-nav="games"]','[data-game="tower"]'):
            page.locator(sel).tap()
    def count():
        return page.evaluate('writes')
    tower()
    page.locator('[data-td-map="0"]').tap()
    assert count()==1
    for action in ('coverage','plan'):
        page.locator(f'[data-td-action="{action}"]').tap()
    page.locator('[data-td-cell="11"]').tap()
    assert count()==1
    page.evaluate('window.failSave=true')
    page.locator('[data-td-action="deployPlan"]').tap()
    assert count()==1
    assert page.evaluate('game.td.towers.length')==1
    warning=page.locator('#td-save-warning')
    retry=page.locator('[data-td-action="retryCheckpoint"]')
    expect(warning).to_contain_text('checkpoint could not be saved')
    backup="() => localStorage.getItem('play-earn-td-save-backup-v1')"
    old_backup=page.evaluate(backup)
    retry.tap()
    expect(retry).to_be_focused()
    assert count()==1 and page.evaluate(backup)==old_backup
    page.evaluate('window.failSave=false;window.failBackup=true')
    retry.tap()
    assert count()==2 and page.evaluate(backup)==old_backup
    expect(warning).to_contain_text('checkpoint is saved, but the backup copy could not be updated')
    page.evaluate('window.failBackup=false')
    retry.tap()
    expect(warning).to_have_count(0)
    expect(page.locator('#td-battle-phase')).to_be_focused()
    assert count()==2 and page.evaluate(backup)!=old_backup
    page.locator('[data-td-action="battleSettings"]').tap()
    assert count()==2
    page.locator('[data-td-action="wave"]').tap()
    assert count()==2
    page.reload()
    tower()
    page.locator('[data-td-action="resume"]').tap()
    expect(page.locator('#td-gold')).to_have_text('175')
    assert page.evaluate('game.td.towers[0].cell')==11
    assert not errors,errors
    browser.close()
    print("No UI-only writes; storage failure retries and the formation reloads.")
