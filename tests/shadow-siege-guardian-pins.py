"""Pinned guardians local preference, filtering, reload and save safety."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap()
    before=page.evaluate("localStorage.getItem('play-earn-td-save-v1')")
    page.locator('[data-td-type="rift"]').tap()
    brief=page.get_by_role('region',name='Selected guardian details')
    brief.get_by_role('button',name='Pin guardian').tap()
    expect(brief.get_by_role('button',name='Unpin guardian')).to_have_attribute('aria-pressed','true')
    page.locator('[data-td-type="quill"]').tap();brief.get_by_role('button',name='Pin guardian').tap()
    toggle=page.get_by_role('button',name='Pinned only · 2');toggle.tap();expect(toggle).to_be_focused()
    cards=page.locator('.td-towers button');expect(cards).to_have_count(2)
    assert set(cards.evaluate_all('els=>els.map(e=>e.dataset.tdType)'))=={'rift','quill'}
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==before
    expect(page.locator('#td-gold')).to_have_text('245')
    page.reload();page.locator('[data-game="tower"]').tap();page.locator('[data-td-action="resume"]').tap()
    page.get_by_role('button',name='Pinned only · 2').tap();expect(cards).to_have_count(2)
    page.locator('[data-td-type="quill"]').tap();brief.get_by_role('button',name='Unpin guardian').tap()
    expect(cards).to_have_count(1);expect(cards.first).to_contain_text('Rift Hammer')
    expect(page.locator('.td-guardian-filter-note')).to_contain_text('Selection: Runic Quill')
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==before
    assert not errors,errors
    b.close()
    print('Pinned guardian preferences persist, preserve filter/selection and never touch battle gold or checkpoint.')
