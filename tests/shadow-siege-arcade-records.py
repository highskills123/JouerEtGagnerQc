"""Arcade personal records persist independently from rewards."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('.tabbar [data-nav="games"]').tap()
    key='play-earn-arcade-records-v1'
    coins=page.evaluate('state().coins')
    page.locator('[data-game="math"]').tap()
    for _ in range(5):
        answer=page.evaluate('game.q.correct');page.locator(f'[data-answer="{answer}"]').tap()
    expect(page.locator('.arcade-result-best')).to_contain_text('New personal best!')
    assert page.evaluate(f'JSON.parse(localStorage.getItem("{key}")).math')=={'completed':1,'best':5}
    page.evaluate('render()');assert page.evaluate(f'JSON.parse(localStorage.getItem("{key}")).math.completed')==1
    page.locator('[data-game="math"]').tap()
    for _ in range(5):
        wrong=page.evaluate('game.q.options.find(x=>x!==game.q.correct)')
        page.locator(f'[data-answer="{wrong}"]').tap()
    assert page.evaluate(f'JSON.parse(localStorage.getItem("{key}")).math')=={'completed':2,'best':5}
    page.locator('[data-nav="games"]').first.tap()
    expect(page.locator('[data-game="math"] .arcade-personal-best')).to_have_text('Best: 5/5')
    page.locator('[data-game="memory"]').tap()
    pairs=page.evaluate('()=>[...new Set(game.deck)].map(x=>game.deck.map((y,i)=>y===x?i:null).filter(i=>i!==null))')
    for a,z in pairs:
        page.locator(f'[data-match="{a}"]').tap();page.locator(f'[data-match="{z}"]').tap()
    expect(page.locator('.arcade-result-best')).to_contain_text('Best: 6 pair attempts')
    assert page.evaluate(f'JSON.parse(localStorage.getItem("{key}")).memory')=={'completed':1,'best':6}
    assert page.evaluate('state().coins')==coins
    page.reload();page.locator('.tabbar [data-nav="games"]').tap()
    expect(page.locator('[data-game="memory"] .arcade-personal-best')).to_have_text('Best: 6 pair attempts')
    page.locator('[data-game="color"]').tap();page.locator('[data-nav="games"]').first.tap()
    assert page.evaluate(f'JSON.parse(localStorage.getItem("{key}")).color===undefined')
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
    assert not errors,errors
    b.close()
    print('Personal records, weaker result, perfect Memory, app reload and unchanged rewards verified.')
