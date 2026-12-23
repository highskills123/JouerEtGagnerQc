"""Prismforge Court featured in both entry points with independent local trial record."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.locator('[data-td-map="0"]').tap();page.locator('[data-td-cell="11"]').tap();page.locator('.tabbar [data-nav="home"]').tap()
    saved=page.evaluate("localStorage.getItem('play-earn-td-save-v1')")
    page.evaluate("""()=>localStorage.setItem('play-earn-td-fixed-training-records-v1',JSON.stringify({'prismforgeTrial:normal':{lives:12,maxLives:15}}))""")
    for tab in ['home','games']:
        page.locator('.tabbar [data-nav="'+tab+'"]').tap()
        feature=page.get_by_role('region',name='Shadow Siege')
        expect(feature.locator('#ss-record-prismforgeTrial')).to_have_text('Best shrine · 80%')
        if tab=='home': feature.get_by_role('button',name='Show 10 more boss trials').tap()
        expect(feature.get_by_role('button',name='Play emberglass challenge')).to_be_visible()
        feature.get_by_role('button',name='Play prismforge challenge').tap()
        expect(page.locator('.td-game-head h2')).to_have_text('Prismforge Bastion')
        expect(page.locator('#td-gold')).to_have_text('2190')
        assert page.evaluate('()=>game.td.fixedKit&&game.td.quickTrial&&game.td.scenario==="prismforgeTrial"')
        assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==saved
    page.locator('.tabbar [data-nav="home"]').tap();page.get_by_role('button',name='Resume saved battle').tap()
    assert page.evaluate('()=>game.td.towers[0].cell===11')
    assert not errors,errors
    b.close()
    print('Prismforge Home and Arcade shortcut, real best score and intact campaign checkpoint verified.')
