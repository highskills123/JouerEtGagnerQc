"""Live training search combines actual record filters and keeps the selected drill and campaign."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
 b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
 page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
 errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
 page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('nav [data-nav="profile"]').tap();page.get_by_role('button',name='Open Training Grounds').tap()
 region=page.get_by_role('region',name='Training Grounds');query=region.get_by_role('searchbox',name='Search training');cards=region.locator('[data-td-drill]:visible')
 before=page.evaluate('()=>({...localStorage})')
 query.fill('opal vanguard');expect(cards).to_have_count(1);expect(cards.first).to_have_attribute('data-td-drill','opalVanguard')
 expect(query).to_be_focused();expect(region.locator('.td-drill-selection')).to_contain_text('1 of 48 drills')
 cards.first.tap();expect(region.locator('.td-drill-selection')).to_contain_text('Selected: Opal Vanguard')
 region.get_by_role('button',name='Tactics').tap();expect(query).to_have_value('opal vanguard');expect(cards).to_have_count(1)
 region.get_by_role('button',name='Perfect shrine').tap();expect(cards).to_have_count(0);expect(region.locator('.td-drill-empty')).to_be_visible()
 expect(region.locator('.td-drill-selection')).to_contain_text('Selected: Opal Vanguard');assert page.evaluate('()=>({...localStorage})')==before
 region.get_by_role('button',name='Any record').tap();query.fill('aiko');assert cards.count()>=3
 query.fill('unfindable');expect(cards).to_have_count(0);expect(region.locator('.td-drill-empty')).to_be_visible()
 region.get_by_role('button',name='Clear',exact=True).tap();expect(query).to_be_focused();expect(query).to_have_value('');expect(cards).to_have_count(27)
 assert page.evaluate('()=>({...localStorage})')==before and page.evaluate('document.documentElement.scrollWidth===innerWidth')
 region.get_by_role('button',name='Start training').tap();assert page.evaluate('()=>game.td.scenario==="opalVanguard"&&game.td.fixedKit')
 assert not errors,errors
 b.close()
 print('Training search by live name, hero and objective; record/category filters, selection and safe launch.')
