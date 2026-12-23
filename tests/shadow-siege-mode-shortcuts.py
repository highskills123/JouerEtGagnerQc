"""Mobile: shortcuts focus sections without starting a match or touching a save."""
import os

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH","/usr/bin/chromium"))
    page=browser.new_page(viewport={"width":320,"height":720},is_mobile=True,has_touch=True)
    errors=[]
    page.on("pageerror",lambda exc: errors.append(str(exc)))
    page.goto(os.getenv("SHADOW_SIEGE_URL","http://127.0.0.1:8765/"))
    for sel in ('nav [data-nav="games"]','[data-game="tower"]'):
        page.locator(sel).tap()
    expect(page.locator('.td-mode-shortcuts button')).to_have_count(6)
    no_overflow = "() => document.documentElement.scrollWidth === window.innerWidth"
    assert page.evaluate(no_overflow)
    for mode,destination in [('training','Training Grounds'),('daily','Daily drill'),
                             ('endless','Endless War'),('hero','Choose your hero'),('guides','Guardian codex'),('campaign','Campaign missions')]:
        page.locator(f'[data-td-jump="{mode}"]').tap()
        target=page.locator(f'#td-jump-{mode}')
        expect(target).to_be_focused()
        expect(target).to_be_in_viewport()
        expect(target).to_contain_text(destination)
        assert page.evaluate("game.td == null && location.hash===''")
        if mode=='guides':
            open_guide=page.get_by_role('button',name='Open guardian codex')
            expect(open_guide).to_be_in_viewport()
            open_guide.tap();expect(page.get_by_role('button',name='Close guardian codex')).to_be_visible()
            page.get_by_role('button',name='Close guardian codex').tap()
    page.locator('[data-td-map="0"]').tap()
    saved = page.evaluate("localStorage.getItem('play-earn-td-save-v1')")
    assert saved
    page.locator('[data-td-action="campaign"]').tap()
    expect(page.locator('[data-td-jump="resume"]')).to_contain_text('Sakura Gate · Wave 1')
    card=page.get_by_role('region', name='Saved battle details')
    expect(card).to_contain_text('Akira')
    expect(card).to_contain_text('Battle gold')
    expect(card).to_contain_text('Resume in preparation')
    assert page.evaluate(no_overflow)
    assert card.evaluate("(el) => el.compareDocumentPosition(document.querySelector('.td-loadout'))===4")
    page.locator('[data-td-jump="resume"]').tap()
    expect(page.locator('#td-jump-resume')).to_be_focused()
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')") == saved
    assert page.evaluate("game.td == null")
    page.locator('#td-jump-resume').tap()
    expect(page.locator('.td-game-head h2')).to_have_text('Sakura Gate')
    page.locator('[data-td-action="campaign"]').tap()
    page.locator('[data-td-action="survival"]').tap()
    page.locator('[data-td-action="replaceCheckpoint"]').tap()
    page.locator('[data-td-action="campaign"]').tap()
    expect(card).to_contain_text('Endless War · Wave 1')
    assert not errors,errors
    browser.close()
    print("320px mobile: mode shortcuts focus existing controls and preserve checkpoints.")
