"""Real bundled atlas in all hero/guardian cards, with no missing per-unit image requests."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=browser.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];missing=[]
    page.on('pageerror',lambda e:errors.append(str(e)))
    page.on('response',lambda r:missing.append(r.url) if r.status==404 and '/art/td-' in r.url and '/td-map-' not in r.url else None)
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    page.locator('[data-game="tower"]').tap()
    heroes=page.locator('.td-hero-card .td-unit-atlas')
    expect(heroes).to_have_count(5)
    assert len(set(heroes.evaluate_all("els=>els.map(e=>getComputedStyle(e).backgroundPosition)")))==5
    assert all('td-hero-atlas.svg' in u for u in heroes.evaluate_all("els=>els.map(e=>getComputedStyle(e).backgroundImage)"))
    page.locator('[data-td-map="0"]').tap()
    towers=page.locator('.td-towers .td-unit-atlas')
    expect(towers).to_have_count(page.evaluate('Object.keys(TowerDefense.TOWERS).length'))
    assert len(set(towers.evaluate_all("els=>els.map(e=>getComputedStyle(e).backgroundPosition)")))==page.evaluate("Object.keys(TowerDefense.TOWERS).length")
    assert all('td-guardian-atlas.svg' in u for u in towers.evaluate_all("els=>els.map(e=>getComputedStyle(e).backgroundImage)"))
    page.locator('[data-td-type="gale"]').tap()
    page.locator('[data-td-cell="11"]').tap()
    expect(page.locator('.td-unit-detail')).to_contain_text('Gale Fan')
    assert page.evaluate("()=>document.documentElement.scrollWidth===innerWidth")
    assert not missing,missing
    assert not errors,errors
    browser.close()
    print('All hero and guardian cards show bundled sprite portraits, with no missing per-unit assets.')
