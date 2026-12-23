"""Guardian codex browse, accurate base stats, real portraits and save safety."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    before=page.evaluate('()=>({...localStorage})')
    button=page.get_by_role('button',name='Open guardian codex')
    button.tap()
    panel=page.get_by_role('region',name='Guardian codex');cards=panel.locator('[data-codex-guardian]')
    expect(cards).to_have_count(19)
    assert cards.locator('.td-unit-atlas').count()==19
    assert len(set(cards.locator('.td-unit-atlas').evaluate_all('els=>els.map(e=>getComputedStyle(e).backgroundPosition)')))==19
    roles=panel.get_by_role('group',name='Guardian codex roles')
    for role,n in [('Damage',7),('Support',8),('Control',4)]:
        selected=roles.get_by_role('button',name=role);selected.tap()
        expect(selected).to_be_focused();expect(cards).to_have_count(n)
    card=panel.locator('[data-codex-guardian="rift"]')
    expect(card).to_contain_text('Rift Hammer');expect(card).to_contain_text('165 gold');expect(card).to_contain_text('36 DMG')
    expect(card).to_contain_text('1.65 tiles');expect(card).to_contain_text('1.80s')
    expect(card).to_contain_text('breaks a shield')
    page.get_by_role('button',name='Close guardian codex').tap()
    expect(cards).to_have_count(0)
    assert page.evaluate('()=>({...localStorage})')==before
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
    assert not errors,errors
    b.close()
    print('Guardian codex base stats, original portraits, touch filters and untouched campaign verified.')
