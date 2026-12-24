"""Live campaign realm search combines status and boss filters without save writes."""
import os,json
from pathlib import Path
from playwright.sync_api import expect,sync_playwright
seed=json.loads(Path(__file__).with_name('fixtures').joinpath('shadow-siege-v390-campaign.json').read_text())['campaign']
with sync_playwright() as p:
 b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
 page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
 errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
 page.goto(os.environ['SHADOW_SIEGE_URL']);page.evaluate('c=>localStorage.setItem("play-earn-td-campaign-v2",JSON.stringify(c))',seed);page.reload()
 page.locator('[data-game="tower"]').tap();before=page.evaluate('()=>({...localStorage})')
 region=page.get_by_role('region',name='Campaign realm list');q=region.get_by_role('searchbox',name='Search realms');cards=region.locator('[data-td-map]:visible')
 expect(cards).to_have_count(23);q.fill('REEF KING');expect(cards).to_have_count(1);expect(cards.first).to_have_attribute('data-td-map','22');expect(q).to_be_focused()
 q.fill('abyssal leviathan');expect(cards).to_have_count(2)
 region.get_by_role('group',name='Filter campaign realms').get_by_role('button',name='Ready').tap();expect(cards).to_have_count(1);expect(q).to_have_value('abyssal leviathan')
 region.get_by_role('group',name='Filter campaign realms').get_by_role('button',name='All',exact=True).tap();q.fill('no match');expect(cards).to_have_count(0);expect(region.locator('#td-realm-search-empty')).to_be_visible()
 region.get_by_role('button',name='Clear',exact=True).tap();expect(q).to_be_focused();expect(cards).to_have_count(23)
 assert page.evaluate('()=>({...localStorage})')==before
 assert page.evaluate('document.documentElement.scrollWidth===innerWidth');assert not errors,errors
 b.close()
 print('Realm name, boss search, status combination, empty state and untouched progression verified.')
