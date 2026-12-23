"""Optional beginner guide continues after waves and leads to real campaign without spending implicitly."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    page.get_by_role('button',name='Start beginner training').tap()
    page.locator('[data-td-cell="11"]').tap();page.locator('[data-td-type="frost"]').tap();page.locator('[data-td-cell="12"]').tap()
    page.locator('[data-td-action="wave"]').tap()
    def finish():
        page.evaluate("()=>{const s=game.td,TD=TowerDefense;for(let i=0;i<50000&&s.phase==='wave';i++)TD.step(s,.05);render()}")
    finish();guide=page.get_by_role('region',name='Beginner training guide');expect(guide).to_contain_text('Wave 1 cleared')
    gold=page.locator('#td-gold').inner_text()
    guide.get_by_role('button',name='Select Spirit Archer · 125 gold').tap();expect(page.locator('#td-gold')).to_have_text(gold)
    page.locator('[data-td-cell="24"]').tap()
    page.locator('[data-td-cell="11"]').tap();page.locator('[data-td-action="upgrade"]').tap()
    page.locator('[data-td-action="wave"]').tap();finish()
    expect(guide).to_contain_text('Final wave')
    guide.get_by_role('button',name='Preview hero position').tap();page.locator('[data-td-cell="33"]').tap()
    page.locator('[data-td-action="wave"]').tap();finish()
    expect(page.locator('.td-result')).to_contain_text('REALM DEFENDED')
    expect(page.get_by_role('region',name='Beginner training complete')).to_contain_text('First defense complete')
    assert page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')") is None
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')") is None
    page.locator('[data-td-action="campaign"]').tap()
    expect(page.locator('[data-td-map="0"]')).to_be_enabled()
    assert not errors,errors
    b.close()
    print('Three-wave beginner guidance, no implicit spend, practice record and campaign handoff verified.')
