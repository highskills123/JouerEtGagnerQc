"""Profile organizes player progress, arcade, account and privacy while preserving routes."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    profile=page.locator('nav [data-nav="profile"]')
    profile.tap()
    player=page.get_by_role('region',name='Player overview')
    arcade=page.get_by_role('region',name='Arcade & cosmetics')
    account=page.get_by_role('region',name='Account',exact=True)
    privacy=page.get_by_role('region',name='Privacy & data')
    expect(player).to_contain_text('Local demo')
    expect(page.get_by_role('region',name='Shadow Siege progress')).to_be_visible()
    expect(account.get_by_role('button',name='Sign in to live account')).to_be_visible()
    expect(privacy.get_by_role('button',name='Reset demo data')).to_be_visible()
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
    assert all(x.bounding_box()['height']>=44 for x in page.locator('.profile-section button').all())
    before=page.evaluate('()=>({...localStorage})')
    arcade.get_by_role('button',name='Open').tap()
    expect(page.get_by_role('heading',name='Theme shop')).to_be_visible()
    profile.tap()
    arcade.get_by_role('button',name='View').tap()
    expect(page.get_by_role('heading',name='Achievements',exact=True)).to_be_visible()
    profile.tap()
    account.get_by_role('button',name='Sign in to live account').tap()
    expect(page.get_by_role('heading',name='Welcome back')).to_be_visible()
    profile.tap()
    assert page.evaluate('()=>({...localStorage})')==before
    assert not errors,errors
    b.close()
    print('Profile sections, accessible touch controls, theme, achievement and account routes preserved.')
