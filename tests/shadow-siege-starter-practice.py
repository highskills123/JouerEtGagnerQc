"""New player onboarding is optional and save-safe, with a real guided first formation."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    before=page.evaluate('()=>({...localStorage})')
    entry=page.get_by_role('button',name='Start beginner training');expect(entry).to_be_visible()
    entry.tap();expect(page.locator('#td-gold')).to_have_text('500')
    guide=page.get_by_role('region',name='Beginner training guide')
    expect(guide).to_contain_text('1 / 3')
    page.locator('[data-td-cell="11"]').tap();expect(guide).to_contain_text('2 / 3')
    expect(page.locator('#td-gold')).to_have_text('430')
    page.locator('[data-td-type="frost"]').tap();page.locator('[data-td-cell="12"]').tap()
    expect(guide).to_contain_text('3 / 3')
    expect(page.locator('#td-gold')).to_have_text('325')
    page.locator('[data-td-action="wave"]').tap();expect(guide).to_have_count(0)
    assert page.evaluate('()=>({...localStorage})')==before
    page.locator('.tabbar [data-nav="home"]').tap();expect(entry).to_be_visible()
    page.get_by_role('button',name='Play next Story mission').tap()
    page.locator('[data-td-cell="11"]').tap();page.locator('.tabbar [data-nav="home"]').tap()
    expect(entry).to_have_count(0)
    assert not errors,errors
    b.close()
    print('Optional beginner guide, explicit real purchases, wave launch and campaign safety verified.')
