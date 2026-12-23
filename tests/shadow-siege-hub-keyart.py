"""The campaign hub mirrors the premium Home art without changing gameplay data."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    for width in [320,390]:
        page=b.new_page(viewport={'width':width,'height':720},is_mobile=True,has_touch=True)
        errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
        page.goto(os.environ['SHADOW_SIEGE_URL']);before=page.evaluate('()=>({...localStorage})')
        page.locator('[data-game="tower"]').tap()
        banner=page.locator('.td-ascension-hero')
        expect(banner.locator('#ss-hub-title')).to_have_text('ECLIPSE')
        expect(banner).to_contain_text('Latest realm · Lunarglass Observatory')
        assert 'ss-dawnwatch-keyart.webp' in banner.locator('.td-campaign-art').evaluate('el=>getComputedStyle(el).backgroundImage')
        assert 'td-realm-18.svg' in banner.locator('.td-campaign-art').evaluate('el=>getComputedStyle(el).backgroundImage')
        assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
        assert page.evaluate('()=>({...localStorage})')==before
        expect(page.locator('[data-td-jump="campaign"]')).to_be_visible()
        assert not errors,errors
        page.close()
    b.close()
    print('Campaign hub premium illustration, latest realm label, responsive UI and save safety verified.')
