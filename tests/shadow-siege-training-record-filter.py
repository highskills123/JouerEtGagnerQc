"""Record status combines with training category, actual kit/difficulty, and preserves selection."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    page.evaluate("""()=>{localStorage.setItem('play-earn-td-fixed-training-records-v1',JSON.stringify({'mixed:normal':{lives:15,maxLives:15},'undertowRelay:normal':{lives:15,maxLives:15},'abyssTrial:normal':{lives:12,maxLives:15},'rush:hard':{lives:12,maxLives:12}}));localStorage.setItem('play-earn-td-training-records-v1',JSON.stringify({'shields:normal':{lives:15,maxLives:15}}))}""")
    page.reload();page.locator('nav [data-nav="profile"]').tap()
    page.get_by_role('button',name='Open Training Grounds').tap();before=page.evaluate('()=>({...localStorage})')
    region=page.get_by_role('region',name='Training Grounds');cards=region.locator('[data-td-drill]')
    status=region.get_by_role('group',name='Training record filter');category=region.get_by_role('group',name='Training categories')
    expect(cards).to_have_count(41)
    status.get_by_role('button',name='Cleared',exact=True).tap();expect(cards).to_have_count(3)
    status.get_by_role('button',name='Perfect shrine').tap();expect(cards).to_have_count(2)
    category.get_by_role('button',name='Tactics').tap();expect(cards).to_have_count(1)
    region.locator('[data-td-drill="undertowRelay"]').tap()
    category.get_by_role('button',name='Bosses').tap();expect(cards).to_have_count(0)
    expect(region.locator('.td-drill-empty')).to_be_visible();expect(region).to_contain_text('Selected: Undertow Relay')
    category.get_by_role('button',name='All').tap()
    status.get_by_role('button',name='Not cleared').tap();expect(cards).to_have_count(38)
    region.locator('[data-td-kit="own"]').tap();expect(cards).to_have_count(40)
    status.get_by_role('button',name='Perfect shrine').tap();expect(cards).to_have_count(1);expect(cards.first).to_have_attribute('data-td-drill','shields')
    region.locator('[data-td-kit="fixed"]').tap();page.locator('[data-td-difficulty="hard"]').tap()
    expect(cards).to_have_count(1);expect(cards.first).to_have_attribute('data-td-drill','rush')
    expect(region).to_contain_text('Selected: Undertow Relay')
    assert page.evaluate('()=>({...localStorage})')==before
    assert not errors,errors
    b.close()
    print('Record filters use actual kit/difficulty, combine categories, preserve selection and do not write.')
