"""One-touch guardian guide from Home and Arcade, with an existing campaign save."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    feature=page.get_by_role('region',name='Shadow Siege')
    def nav(dest):
        btn=page.locator('nav [data-nav="'+dest+'"]')
        box=btn.bounding_box();x,y=box['x']+box['width']/2,box['y']+box['height']/2
        assert page.evaluate("([x,y,d])=>document.elementFromPoint(x,y)?.closest('button')?.dataset.nav===d",[x,y,dest]),(dest,box)
        page.touchscreen.tap(x,y)
        expect(btn).to_have_attribute('aria-current','page')
        expect(feature).to_be_visible()

    guide=feature.get_by_role('button',name='Compare 28 guardians')
    assert guide.bounding_box()['height']>=44
    guide.tap()
    expect(page.locator('#td-jump-guides')).to_be_focused()
    expect(page.locator('#td-jump-guides')).to_be_in_viewport()
    expect(page.get_by_role('button',name='Close guardian codex')).to_be_visible()
    assert page.evaluate("()=>game.td===null&&!localStorage.getItem('play-earn-td-save-v1')")
    expect(page.get_by_role('region',name='Guardian comparison')).to_be_visible()
    assert page.evaluate('()=>window.scrollY<100')
    page.get_by_role('button',name='Support',exact=True).tap()
    expect(page.get_by_text('Briar Warder',exact=True)).to_be_visible()
    assert page.locator('nav [data-nav="home"]').evaluate('e=>{const r=e.getBoundingClientRect();return e.contains(document.elementFromPoint(r.x+r.width/2,r.y+r.height/2))}')
    nav('home')
    feature.get_by_role('button',name='Open Shadow Siege').tap()
    page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-cell="11"]').tap()
    nav('games')
    before=page.evaluate('()=>({...localStorage})')
    guide.tap()
    expect(page.locator('#td-jump-guides')).to_be_focused()
    assert page.evaluate('()=>game.td===null&&game.tdGuardianCodexOpen&&game.tdDirectGuide')
    page.get_by_role('button',name='Back to campaign').tap()
    expect(page.locator('#ss-hub-title')).to_be_focused()
    assert page.evaluate('()=>window.scrollY<100')
    assert page.locator('nav [data-nav="games"]').evaluate('e=>{const r=e.getBoundingClientRect();return e.contains(document.elementFromPoint(r.x+r.width/2,r.y+r.height/2))}')
    assert page.evaluate('()=>({...localStorage})')==before
    nav('games')
    feature.get_by_role('button',name='Resume saved battle').tap()
    assert page.evaluate('()=>game.td.towers.length===1&&game.td.towers[0].cell===11')
    assert page.evaluate('()=>({...localStorage})')==before
    assert not errors,errors
    b.close()
    print('Direct guardian guide from both main screens, touch/filter and untouched campaign verified.')
