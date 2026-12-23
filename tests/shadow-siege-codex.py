"""The illustrated, filterable enemy codex is useful without touching a save."""
import os
from playwright.sync_api import expect, sync_playwright
with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=browser.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[]
    page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    page.locator('[data-game="tower"]').tap()
    page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-cell="11"]').tap()
    page.locator('[data-td-action="campaign"]').tap()
    before=page.evaluate('() => ({...localStorage})')
    codex=page.get_by_role('region',name='Enemy codex')
    codex.get_by_role('button',name='Open codex').tap()
    cards=codex.locator('[data-codex-enemy]')
    types=page.evaluate('() => Object.keys(TowerDefense.ENEMIES)')
    expect(cards).to_have_count(len(types))
    assert set(cards.evaluate_all('els=>els.map(e=>e.dataset.codexEnemy)'))==set(types)
    assert page.evaluate('() => document.documentElement.scrollWidth===innerWidth')
    assert codex.locator('[data-codex-enemy="cog"] .td-codex-icon').evaluate('el=>getComputedStyle(el).backgroundSize')=='384px 3968px'
    assert codex.locator('[data-codex-enemy="cog"] .td-codex-icon').evaluate('el=>getComputedStyle(el).backgroundPositionY')=='-2112px'
    for enemy in types:
        card=cards.filter(has=page.locator('strong',has_text=page.evaluate(f'TowerDefense.ENEMIES[{enemy!r}].name')))
        expect(card.first).to_contain_text(str(page.evaluate(f'TowerDefense.ENEMIES[{enemy!r}].hp'))+' HP')
    bosses=codex.get_by_role('button',name='Bosses')
    bosses.tap()
    expect(bosses).to_be_focused()
    expect(bosses).to_have_attribute('aria-pressed','true')
    expect(cards).to_have_count(14)
    expect(codex.locator('[data-codex-enemy="tempest"]')).to_contain_text('Slow or freeze')
    expect(codex.locator('[data-codex-enemy="empress"]')).to_contain_text('Crown Reflections')
    expect(codex.locator('[data-codex-enemy="boss"]')).to_contain_text('Eclipse Ward')
    codex.get_by_role('button',name='Summons').tap()
    expect(cards).to_have_count(2)
    expect(codex.locator('[data-codex-enemy="splinter"]')).to_contain_text('No extra bounty')
    codex.get_by_role('button',name='Monsters').tap()
    expect(cards).to_have_count(len(types)-16)
    expect(codex.locator('[data-codex-enemy="warden"]')).to_contain_text('Prism Scribe')
    codex.get_by_role('button',name='Close codex').tap()
    expect(cards).to_have_count(0)
    assert page.evaluate('() => ({...localStorage})')==before
    page.locator('[data-td-action="resume"]').tap()
    assert page.evaluate('() => game.td.towers[0].cell===11')
    assert not errors,errors
    browser.close()
    print('All enemy types, real base stats, boss and summon filters, tactics and save-safe codex verified.')
