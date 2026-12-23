"""Filter and return from arcade games without hiding Shadow Siege."""
import os
from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH","/usr/bin/chromium"))
    page=browser.new_page(viewport={"width":320,"height":720},is_mobile=True,has_touch=True)
    errors=[]
    missing=[]
    page.on("pageerror",lambda error:errors.append(str(error)))
    page.on("response",lambda r:missing.append(r.url) if r.status==404 and '/art/' in r.url else None)
    page.goto(os.getenv("SHADOW_SIEGE_URL","http://127.0.0.1:8765/"))
    nav=page.get_by_role('navigation',name='Main navigation')
    expect(nav.get_by_role('button',name='Home')).to_have_attribute('aria-current','page')
    nav.get_by_role('button',name='Arcade').tap()
    shelf=page.get_by_role('region',name='More arcade games')
    games=shelf.locator('[data-game]')
    expect(games).to_have_count(6)
    expect(shelf.get_by_role('status')).to_have_text('6 of 6 games')
    filters=shelf.get_by_role('group',name='Filter arcade games')
    category=filters.get_by_role('button',name='Word & trivia')
    assert all(button.bounding_box()['height']>=44 for button in filters.get_by_role('button').all())
    category.tap()
    expect(category).to_be_focused()
    expect(category).to_have_attribute('aria-pressed','true')
    expect(games).to_have_count(2)
    expect(page.get_by_role('region',name='Shadow Siege')).to_be_visible()
    word=games.filter(has_text='Word Shuffle');word.scroll_into_view_if_needed();top=word.bounding_box()['y']
    word.tap()
    expect(page.get_by_role('heading',name='Word Shuffle')).to_be_focused()
    expect(nav.get_by_role('button',name='Arcade')).to_have_attribute('aria-current','page')
    page.locator('button.back[data-nav="games"]').tap()
    expect(category).to_have_attribute('aria-pressed','true')
    expect(games).to_have_count(2)
    expect(word).to_be_focused();expect(word).to_be_in_viewport()
    assert abs(word.bounding_box()['y']-top)<35
    filters.get_by_role('button',name='Puzzles').tap()
    expect(games).to_have_count(4)
    filters.get_by_role('button',name='All',exact=True).tap()
    assert {b.get_attribute('data-game') for b in games.all()}=={'memory','math','sequence','color','word','trivia'}
    assert page.evaluate("() => document.documentElement.scrollWidth===window.innerWidth")
    assert not errors and not missing,(errors,missing)
    browser.close()
    print('Mobile arcade filters, current tab, all six games and return navigation passed.')
