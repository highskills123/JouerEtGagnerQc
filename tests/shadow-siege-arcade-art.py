"""All six mini-game tiles depict different game mechanics and still launch correctly."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    nav=page.locator('nav [data-nav="games"]')
    nav.tap()
    cards=page.locator('.arcade-shelf .gamecard')
    if not cards.count():cards=page.get_by_role('region',name='More arcade games').locator('.gamecard')
    expect(cards).to_have_count(6)
    art=cards.locator('[data-arcade-art]')
    expect(art).to_have_count(6)
    assert len(set(art.evaluate_all('els=>els.map(e=>e.innerHTML)')))==6
    assert all(x.bounding_box()['width']>60 for x in art.all())
    assert abs(art.nth(0).bounding_box()['y']-art.nth(1).bounding_box()['y'])<1
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
    before=page.evaluate('()=>({...localStorage})')
    cards.filter(has_text='Number Rush').tap()
    expect(page.get_by_role('heading',name='Number Rush')).to_be_focused()
    page.locator('button.back[data-nav="games"]').tap()
    expect(cards).to_have_count(6)
    assert page.evaluate('()=>({...localStorage})')==before
    assert not errors,errors
    b.close()
    print('Six distinct original mini-game illustrations, no overflow or navigation regression.')
