"""Find real boss encounters using independent realm-status and boss filters."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    cards=page.locator('[data-td-map]')
    before=page.evaluate('()=>({...localStorage})')
    expect(cards).to_have_count(25)
    toggle=page.locator('[data-td-action="bossFilterToggle"]')
    toggle.tap()
    group=page.get_by_role('group',name='Filter realms by boss')
    expect(group.get_by_role('button')).to_have_count(19)
    matriarch=group.get_by_role('button',name='Astral Matriarch')
    matriarch.tap();expect(matriarch).to_be_focused();expect(cards).to_have_count(3);expect(cards.first).to_be_disabled()
    expect(cards.first).to_contain_text('Aurora Observatory')
    statuses=page.get_by_role('group',name='Filter campaign realms')
    statuses.get_by_role('button',name='Ready').tap();expect(cards).to_have_count(0)
    statuses.get_by_role('button',name='Locked').tap();expect(cards).to_have_count(3)
    group.get_by_role('button',name='Any boss').tap();expect(cards).to_have_count(22)
    statuses.get_by_role('button',name='All',exact=True).tap();expect(cards).to_have_count(25)
    group.get_by_role('button',name='Abyssal Leviathan').tap();expect(cards).to_have_count(2);expect(cards.first).to_contain_text('Abyssal Harbor');group.get_by_role('button',name='Reef King').tap();expect(cards).to_have_count(2);expect(cards.first).to_contain_text('Coral Sanctum');group.get_by_role('button',name='Opal Sphinx').tap();expect(cards).to_have_count(2);expect(cards.first).to_contain_text('Opal Cathedral');group.get_by_role('button',name='Prism Oracle').tap();expect(cards).to_have_count(1);expect(cards.first).to_contain_text('Threefold Citadel')
    toggle.tap();expect(group).to_be_hidden()
    assert page.evaluate('()=>({...localStorage})')==before
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
    assert not errors,errors
    b.close()
    print('Sixteen boss filters combine with campaign status without changing progression.')
