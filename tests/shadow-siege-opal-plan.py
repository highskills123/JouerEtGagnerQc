"""Potential shared route coverage for Moon Etcher and Opal Spear, no implicit purchase."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
 b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
 page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
 errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
 page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
 page.evaluate('()=>{game.td.gold=800;render()}')
 page.locator('[data-td-type="etcher"]').tap();page.locator('[data-td-cell="11"]').tap()
 page.locator('[data-td-type="opalspear"]').tap();before=page.evaluate('()=>({...localStorage})');gold=page.evaluate('game.td.gold')
 page.locator('[data-td-action="plan"]').tap();expect(page.locator('.td-plan-suggestions')).to_contain_text('Most shared Etcher/Spear tiles first')
 count=page.evaluate('()=>TowerDefense.deploymentPlan(game.td,"opalspear",12).markOverlapTiles.length');assert count>0
 page.locator('[data-td-cell="12"]').tap();expect(page.locator('.td-plan-details')).to_contain_text(f'{count} shared route tiles with Moon Etcher (potential mark coverage)')
 page.locator('[data-td-cell="79"]').tap();expect(page.locator('.td-plan-details')).to_contain_text('0 shared route tiles with Moon Etcher')
 assert page.evaluate('()=>({...localStorage})')==before and page.evaluate('game.td.gold')==gold
 page.locator('[data-td-cell="12"]').tap();page.locator('[data-td-action="deployPlan"]').tap();assert page.evaluate('game.td.gold')==gold-165
 page.locator('[data-td-type="etcher"]').tap();page.locator('[data-td-action="plan"]').tap();page.locator('[data-td-cell="13"]').tap()
 expect(page.locator('.td-plan-details')).to_contain_text('shared route tiles with Opal Spear')
 assert not errors,errors
 b.close()
 print('Opal pair placement: actual shared tile centers, sorted suggestions, reciprocal coverage and explicit purchase.')
