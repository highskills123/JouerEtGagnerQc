"""Next campaign mission respects difficulty and protects an existing battle."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    page.evaluate("""()=>localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify({records:Object.fromEntries(Array.from({length:3},(_,i)=>[i+':normal',{stars:3,lives:15,maxLives:15}])),talents:{},spent:0}))""")
    page.locator('[data-game="tower"]').tap()
    card=page.get_by_role('region',name='Next campaign mission')
    expect(card).to_contain_text('Frozen Peaks');expect(card).to_contain_text('3/19 cleared')
    before=page.evaluate('()=>({...localStorage})')
    picker=card.get_by_role('group',name='Campaign difficulty')
    hard=picker.get_by_role('button',name='Elite');hard.tap();expect(hard).to_be_focused();expect(hard).to_have_attribute('aria-pressed','true')
    expect(card).to_contain_text('Sakura Gate');expect(card).to_contain_text('Elite')
    assert page.evaluate('()=>({...localStorage})')==before
    picker.get_by_role('button',name='Story').tap()
    page.locator('[data-td-map="0"]').tap();page.locator('[data-td-cell="11"]').tap()
    page.locator('[data-td-action="campaign"]').tap()
    saved=page.evaluate('()=>({...localStorage})')
    button=card.get_by_role('button',name='Start next mission');button.tap()
    review=page.get_by_role('region',name='Start a new battle?')
    expect(review).to_contain_text('New: Frozen Peaks')
    review.get_by_role('button',name='Keep current save').tap()
    expect(button).to_be_focused()
    assert page.evaluate('()=>({...localStorage})')==saved
    button.tap();review.get_by_role('button',name='Start new battle').tap()
    expect(page.locator('.td-game-head h2')).to_have_text('Frozen Peaks')
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
    assert not errors,errors
    b.close()
    print('Recommended next mission, difficulty changes, original checkpoint and explicit launch verified.')
