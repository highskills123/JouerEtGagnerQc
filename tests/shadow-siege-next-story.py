"""Home next Story mission: actual progression, save review and direct entry."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    card=page.locator('.ss-next-story');expect(card).to_contain_text('Sakura Gate')
    for width in (320,390):
        page.set_viewport_size({'width':width,'height':760})
        actions=page.locator('.ss-feature-actions').bounding_box();box=card.bounding_box()
        assert abs(actions['width']-box['width'])<=2,(width,actions,box)
        assert card.get_by_role('button',name='Play next Story mission').bounding_box()['height']>=44
        assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
    card.get_by_role('button',name='Play next Story mission').tap();expect(page.locator('.td-game-head h2')).to_have_text('Sakura Gate')
    page.locator('[data-td-cell="11"]').tap();before=page.evaluate("localStorage.getItem('play-earn-td-save-v1')")
    page.evaluate("""()=>localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify({records:{'0:normal':{stars:3,lives:15,maxLives:15}},talents:{},spent:0}))""")
    page.locator('nav [data-nav="home"]').tap();expect(card).to_contain_text('Moon District')
    card.get_by_role('button',name='Play next Story mission').tap()
    review=page.locator('.td-replace-review');expect(review).to_contain_text('Moon District');expect(review).to_contain_text('Sakura Gate')
    assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==before
    page.locator('[data-td-action="keepCheckpoint"]').tap();assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==before
    page.locator('nav [data-nav="games"]').tap();expect(card).to_contain_text('Moon District')
    card.get_by_role('button',name='Play next Story mission').tap();page.locator('[data-td-action="replaceCheckpoint"]').tap()
    expect(page.locator('.td-game-head h2')).to_have_text('Moon District')
    assert page.evaluate('()=>game.td.map===1&&game.td.difficulty==="normal"')
    assert not errors,errors
    b.close()
    print('Home and Arcade next Story shortcut, progress, keep old save and explicit replacement verified.')
