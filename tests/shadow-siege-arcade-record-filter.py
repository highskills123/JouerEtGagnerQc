"""Arcade filters real local completion data, order and no reward or campaign writes."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
 b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
 page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
 errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
 page.goto(os.environ['SHADOW_SIEGE_URL'])
 page.evaluate("""()=>localStorage.setItem('play-earn-arcade-records-v1',JSON.stringify({math:{completed:5,best:4},memory:{completed:2,best:7},word:{completed:9,best:5}}))""")
 page.reload();page.locator('nav [data-nav="games"]').tap();before=page.evaluate('()=>({...localStorage})')
 shelf=page.get_by_role('region',name='More arcade games');cards=shelf.locator('[data-game]')
 filt=shelf.get_by_role('group',name='Arcade record filter');order=shelf.get_by_role('group',name='Arcade order');cat=shelf.get_by_role('group',name='Filter arcade games')
 filt.get_by_role('button',name='Played',exact=True).tap();expect(cards).to_have_count(3)
 order.get_by_role('button',name='Most played').tap();expect(order.get_by_role('button',name='Most played')).to_be_focused()
 assert cards.evaluate_all('els=>els.map(e=>e.dataset.game)')==['word','math','memory']
 expect(cards.first.locator('.arcade-play-count')).to_have_text('9 completed games')
 cat.get_by_role('button',name='Word & trivia').tap();expect(cards).to_have_count(1);expect(cards.first).to_have_attribute('data-game','word')
 filt.get_by_role('button',name='Unplayed',exact=True).tap();expect(cards).to_have_count(1);expect(cards.first).to_have_attribute('data-game','trivia')
 assert page.evaluate('()=>({...localStorage})')==before
 page.locator('[data-game="trivia"]').tap();page.locator('button.back[data-nav="games"]').tap()
 expect(filt.get_by_role('button',name='Unplayed',exact=True)).to_have_attribute('aria-pressed','true');expect(cards.first).to_have_attribute('data-game','trivia')
 assert page.evaluate('()=>({...localStorage})')==before
 assert page.evaluate('document.documentElement.scrollWidth===innerWidth');assert not errors,errors
 b.close()
 print('Arcade real local record filters and order, return from game and unchanged saves verified.')
