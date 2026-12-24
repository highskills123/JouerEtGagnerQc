"""Campaign realm filters reflect difficulty and progress without editing any saves."""
import os,json
from pathlib import Path
from playwright.sync_api import expect,sync_playwright
seed=json.loads(Path(__file__).with_name('fixtures').joinpath('shadow-siege-v120-campaign.json').read_text())['campaign']
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    page.evaluate("(campaign)=>localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify(campaign))",seed)
    page.reload();page.locator('[data-game="tower"]').tap()
    before=page.evaluate('()=>({...localStorage})')
    group=page.get_by_role('group',name='Filter campaign realms')
    cards=page.locator('[data-td-map]')
    expect(cards).to_have_count(23);expect(page.locator('.td-map-progress')).to_contain_text('3/23 cleared')
    for label,count in [('Ready',1),('Cleared',3),('Locked',19),('All',23)]:
        btn=group.get_by_role('button',name=label);btn.tap()
        expect(btn).to_be_focused();expect(btn).to_have_attribute('aria-pressed','true')
        expect(cards).to_have_count(count);expect(page.locator('.td-map-count')).to_contain_text(f'{count} of 23 realms')
        if label=='Locked':assert cards.evaluate_all('els=>els.every(e=>e.disabled)')
        assert page.evaluate('()=>({...localStorage})')==before
    group.get_by_role('button',name='Cleared').tap()
    page.locator('[data-td-difficulty="hard"]').tap()
    expect(cards).to_have_count(0);expect(page.locator('.td-map-progress')).to_contain_text('0/23 cleared')
    expect(page.locator('.td-map-empty')).to_contain_text('Elite')
    group.get_by_role('button',name='Ready').tap()
    expect(cards).to_have_count(4)
    assert page.evaluate('()=>({...localStorage})')==before
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
    assert not errors,errors
    b.close()
    print('Campaign realm filters, difficulty-aware counts, locked controls and save safety verified.')
