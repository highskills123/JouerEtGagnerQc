"""Home keeps the featured challenge and daily section compact; Arcade shows all."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    feature=page.get_by_role('region',name='Shadow Siege');daily=page.get_by_role('region',name='Today')
    before=page.evaluate('()=>({...localStorage})')
    toggle=feature.get_by_role('button',name='Show 8 more boss trials');archive=feature.locator('#ss-feature-archive')
    expect(archive).to_be_hidden();expect(feature.get_by_role('button',name='Play prismforge challenge')).to_be_visible()
    y=daily.evaluate('el=>el.getBoundingClientRect().top+scrollY');toggle.tap()
    visible=feature.get_by_role('button',name='Hide older boss trials')
    expect(visible).to_be_focused();expect(visible).to_have_attribute('aria-expanded','true')
    expect(archive).to_be_visible();expect(archive.get_by_role('button')).to_have_count(8)
    assert daily.evaluate('el=>el.getBoundingClientRect().top+scrollY')>y+100
    assert page.evaluate('()=>({...localStorage})')==before
    visible.tap();expect(archive).to_be_hidden();expect(toggle).to_be_focused()
    page.locator('.tabbar [data-nav="games"]').tap()
    expect(archive).to_be_visible();expect(archive.get_by_role('button')).to_have_count(8)
    expect(toggle).to_have_count(0)
    page.locator('.tabbar [data-nav="home"]').tap();expect(archive).to_be_hidden()
    assert page.evaluate('()=>({...localStorage})')==before
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
    assert not errors,errors
    b.close()
    print('Compact Home, older challenges toggle, daily position, Arcade all buttons and save safety verified.')
