"""Direct compact Training browser from profile, default fixed Story and save safe."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap();page.locator('[data-td-cell="11"]').tap()
    page.locator('[data-td-action="campaign"]').tap()
    def nav(dest):
        btn=page.locator('nav [data-nav="'+dest+'"]');box=btn.bounding_box();x=box['x']+box['width']/2;y=box['y']+box['height']/2
        assert page.evaluate("([x,y,d])=>document.elementFromPoint(x,y)?.closest('button')?.dataset.nav===d",[x,y,dest])
        page.touchscreen.tap(x,y)
        expect(btn).to_have_attribute('aria-current','page')
    nav('profile');before=page.evaluate('()=>({...localStorage})')
    page.get_by_role('button',name='Open Training Grounds').tap()
    expect(page.get_by_role('region',name='Training browser')).to_be_visible()
    expect(page.locator('#td-jump-training')).to_be_focused()
    region=page.get_by_role('region',name='Training Grounds')
    expect(region.locator('[data-td-kit="fixed"]')).to_have_attribute('aria-pressed','true')
    expect(page.locator('[data-td-difficulty="normal"]')).to_have_attribute('aria-pressed','true')
    region.get_by_role('button',name='Tactics').tap();region.locator('[data-td-drill="undertowRelay"]').tap()
    expect(region).to_contain_text('Selected: Undertow Relay')
    assert page.evaluate('()=>({...localStorage})')==before
    region.get_by_role('button',name='Start training').tap()
    assert page.evaluate('()=>game.td.scenario==="undertowRelay"&&game.td.fixedKit&&game.td.difficulty==="normal"&&!game.tdDirectTraining')
    assert page.evaluate('()=>({...localStorage})')==before
    nav('profile');page.get_by_role('button',name='Resume saved battle').tap()
    assert page.evaluate('()=>game.td.mode==="campaign"&&game.td.towers[0].cell===11')
    assert not errors,errors
    b.close()
    print('Profile direct Training browser, fixed Story default, actual selected exercise and preserved campaign.')
