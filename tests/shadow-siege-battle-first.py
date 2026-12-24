"""At direct campaign entry, terrain and four quick taps occupy the real viewport."""
import os
from playwright.sync_api import sync_playwright
with sync_playwright() as p:
 b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
 for w,h in [(320,720),(390,844)]:
  page=b.new_page(viewport={'width':w,'height':h},is_mobile=True,has_touch=True)
  page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
  field=page.locator('.td-field').bounding_box();quick=page.locator('.td-quick-grid').bounding_box();nav=page.locator('.tabbar').bounding_box()
  assert field['y']<320 and field['width']>=w-15 and quick['y']+quick['height']<nav['y'],(w,field,quick,nav)
  assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
  page.locator('[data-td-quick="blade"]').tap();page.locator('[data-td-cell="11"]').tap()
  assert page.evaluate('()=>game.td.towers.length===1')
  page.close()
 b.close()
 print('Terrain, HUD and quick deploy visible without scrolling at both mobile viewports.')
