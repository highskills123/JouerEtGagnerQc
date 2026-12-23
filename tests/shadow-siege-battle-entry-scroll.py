"""From deeply scrolled hub routes, the new battlefield should appear, not the bottom roster."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':390,'height':844},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    mapcard=page.locator('[data-td-map="0"]');mapcard.scroll_into_view_if_needed();assert page.evaluate('scrollY')>1000
    mapcard.tap();phase=page.locator('#td-battle-phase');expect(phase).to_be_in_viewport();expect(phase).to_be_focused()
    expect(page.locator('#td-canvas')).to_be_in_viewport()
    card=page.locator('[data-td-type="hunter"]');card.scroll_into_view_if_needed();card.tap();expect(card).to_be_in_viewport();assert page.evaluate('scrollY')>500
    page.locator('[data-td-action="campaign"]').tap()
    page.locator('[data-td-drill="briarGrove"]').tap();page.locator('[data-td-kit="fixed"]').tap();start=page.locator('[data-td-action="practice"]');start.scroll_into_view_if_needed();assert page.evaluate('scrollY')>1000
    start.tap();expect(phase).to_be_in_viewport();expect(phase).to_be_focused();expect(page.locator('#td-canvas')).to_be_in_viewport()
    page.locator('[data-td-action="campaign"]').tap();resume=page.locator('[data-td-action="resume"]');resume.scroll_into_view_if_needed();resume.tap()
    expect(phase).to_be_in_viewport();expect(phase).to_be_focused();expect(page.locator('#td-canvas')).to_be_in_viewport()
    assert not errors,errors
    b.close()
    print('Deep hub route now opens field directly; roster scrolling and campaign resume preserved.')
