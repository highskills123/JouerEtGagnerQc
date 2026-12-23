"""Enemy codex tactical lookup and category isolation, no campaign writes."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.locator('[data-td-map="0"]').tap();page.locator('[data-td-cell="11"]').tap();page.locator('[data-td-action="campaign"]').tap()
    before=page.evaluate('()=>({...localStorage})')
    codex=page.get_by_role('region',name='Enemy codex');codex.get_by_role('button',name='Open codex').tap()
    query=codex.get_by_role('searchbox',name='Search foes')
    visible=codex.locator('[data-codex-enemy]:visible')
    total=page.evaluate('()=>Object.keys(TowerDefense.ENEMIES).length')
    expect(visible).to_have_count(total)
    query.fill('THORN CHARGER');expect(visible).to_have_count(1)
    expect(visible.first).to_have_attribute('data-codex-enemy','thorncharger')
    expect(query).to_be_focused()
    query.fill('freeze')
    ids=visible.evaluate_all('els=>els.map(e=>e.dataset.codexEnemy)')
    assert 'briarqueen' in ids and 'thorncharger' in ids
    codex.get_by_role('button',name='Bosses').tap();expect(query).to_have_value('freeze')
    ids=visible.evaluate_all('els=>els.map(e=>e.dataset.codexEnemy)')
    assert 'briarqueen' in ids and 'thorncharger' not in ids
    query.fill('nothing-matches');expect(visible).to_have_count(0);expect(codex.locator('#td-enemy-search-empty')).to_be_visible()
    codex.get_by_role('button',name='Clear').tap();expect(query).to_be_focused();expect(visible).to_have_count(15)
    codex.get_by_role('button',name='Close codex').tap()
    assert page.evaluate('()=>({...localStorage})')==before
    page.locator('[data-td-action="resume"]').tap();assert page.evaluate('()=>game.td.towers[0].cell===11')
    assert not errors,errors
    b.close()
    print('Enemy name/ability/counter search, boss filter, empty state, clear and recovered campaign verified.')
