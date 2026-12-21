"""Mobile Home: play first, with the same daily and wallet routes."""
import os
from playwright.sync_api import expect, sync_playwright
with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH","/usr/bin/chromium"))
    page=browser.new_page(viewport={"width":320,"height":720},is_mobile=True,has_touch=True)
    errors=[]
    page.on('pageerror', lambda error: errors.append(str(error)))
    page.goto(os.getenv("SHADOW_SIEGE_URL","http://127.0.0.1:8765/"))
    today=page.get_by_role('region',name='Today',exact=True)
    wallet=page.get_by_role('region',name='Wallet overview')
    assert page.evaluate("() => document.documentElement.scrollWidth===window.innerWidth")
    assert page.evaluate("""() => {
        const y=id=>document.querySelector(id).getBoundingClientRect().top;
        return y('.ss-spotlight')<y('.home-today') && y('.home-today')<y('.gamecard')
            && y('.gamecard')<y('.home-wallet');
    }""")
    expect(today).to_contain_text('0/3 games')
    claim=today.get_by_role('button',name='Claim 50 coins')
    assert claim.bounding_box()['height']>=44
    claim.tap()
    expect(today).to_contain_text('Checked in')
    expect(wallet).to_contain_text('170')
    expect(wallet).to_contain_text('Demo cash balance · USD')
    wallet.get_by_role('button',name='Open wallet').tap()
    expect(page.get_by_role('heading',name='Wallet',exact=True)).to_be_visible()
    expect(page.get_by_role('button',name='Cash out',exact=False)).to_be_visible()
    page.locator('nav [data-nav="home"]').tap()
    page.get_by_role('button',name='Browse offers').tap()
    expect(page.get_by_role('heading',name='Earn rewards',exact=True)).to_be_visible()
    page.locator('nav [data-nav="home"]').tap()
    today.get_by_role('button',name='Play games').tap()
    expect(page.get_by_role('heading',name='Arcade',exact=True)).to_be_visible()
    assert not errors,errors
    browser.close()
    print('Mobile Home puts play first and preserves check-in, wallet, offers and arcade routes.')
