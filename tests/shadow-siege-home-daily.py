"""Home daily drill uses the current local date, same fixed scenario and separate record."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    card=page.locator('.home-shadow-drill')
    expect(card).to_contain_text('Practice only · No record today')
    day=page.evaluate('()=>TowerUI.dailyOverview().day')
    before=page.evaluate('()=>({...localStorage})')
    card.get_by_role('button',name='Play daily drill').tap()
    assert page.evaluate('(day)=>game.td.mode==="practice"&&game.td.fixedKit&&game.td.dailyDay===day',day)
    assert page.evaluate('()=>({...localStorage})')==before
    page.locator('nav [data-nav="home"]').tap()
    page.evaluate('(day)=>localStorage.setItem("play-earn-td-daily-training-v1",JSON.stringify({day,lives:9,maxLives:12}))',day)
    page.reload()
    expect(card).to_contain_text('Best today · 75% shrine')
    expect(card.get_by_role('button',name='Replay daily drill')).to_be_visible()
    # A stale Home card from a previous date must never launch the wrong drill.
    page.locator('[data-shadow-day]').evaluate('(el,day)=>el.dataset.shadowDay=String(day-1)',day)
    card.get_by_role('button',name='Replay daily drill').tap()
    assert page.evaluate('()=>game.type==="tower"&&game.td===null')
    assert not errors,errors
    b.close()
    print('Home daily drill opens current fixed kit, reads separate best and refuses stale date.')
