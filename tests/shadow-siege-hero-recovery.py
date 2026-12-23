"""Move preview and net recovery reflect Aurora Well plus Star Weaver."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.locator('[data-td-drill="runeWatch"]').tap();page.locator('[data-td-kit="fixed"]').tap();page.locator('[data-td-action="practice"]').tap()
    page.locator('[data-td-type="weaver"]').tap();page.locator('[data-td-cell="10"]').tap()
    page.locator('[data-td-action="moveHero"]').tap()
    tile=page.locator('[data-td-cell="11"]')
    expect(tile).to_have_attribute('aria-label',__import__('re').compile('150% hero skill recovery'))
    expect(tile.locator('.td-hero-recovery-tile')).to_have_text('150%')
    before=page.evaluate('()=>game.td.hero.cell')
    assert before!=11
    tile.tap()
    expect(page.locator('#td-hero-rate')).to_have_text('Skill recovery · 150%')
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth&&innerWidth===320')
    assert page.evaluate('()=>game.td.hero.cell')==11
    page.locator('[data-td-action="moveHero"]').tap();page.locator('[data-td-cell="35"]').tap()
    expect(page.locator('#td-hero-rate')).to_be_hidden()
    assert not errors,errors
    b.close()
    print('Hero destination preview and actual 150%/100% net recovery verified.')
