"""Live name / ability search, role and sort combine without save changes."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    page.get_by_role('button',name='Compare 28 guardians').tap()
    before=page.evaluate('()=>({...localStorage})')
    query=page.get_by_role('searchbox',name='Search guardians')
    visible=page.locator('[data-codex-guardian]:visible')
    expect(visible).to_have_count(28)
    query.fill('thorn netter');expect(visible).to_have_count(1)
    expect(visible.first).to_have_attribute('data-codex-guardian','netter')
    expect(query).to_be_focused();expect(page.locator('#td-guardian-search-count')).to_contain_text('1 of 28')
    query.fill('shield')
    ids=visible.evaluate_all('els=>els.map(e=>e.dataset.codexGuardian)')
    assert 'prism' in ids and 'netter' in ids
    page.get_by_role('group',name='Guardian codex roles').get_by_role('button',name='Support').tap()
    expect(query).to_have_value('shield')
    assert 'prism' in visible.evaluate_all('els=>els.map(e=>e.dataset.codexGuardian)') and 'netter' not in visible.evaluate_all('els=>els.map(e=>e.dataset.codexGuardian)')
    page.get_by_role('button',name='Lowest cost').tap()
    costs=visible.evaluate_all('els=>els.map(e=>TowerDefense.TOWERS[e.dataset.codexGuardian].cost)')
    assert costs==sorted(costs)
    query.fill('impossible-guardian');expect(visible).to_have_count(0)
    expect(page.locator('#td-guardian-search-empty')).to_be_visible()
    page.get_by_role('button',name='Clear',exact=True).tap();expect(query).to_be_focused();expect(query).to_have_value('')
    expect(visible).to_have_count(11);expect(page.locator('#td-guardian-search-empty')).not_to_be_visible()
    assert page.evaluate('()=>({...localStorage})')==before
    assert page.evaluate('()=>document.documentElement.scrollWidth===innerWidth')
    assert not errors,errors
    b.close()
    print('Live guardian search, role/sort, empty state, clear and untouched saves verified.')
