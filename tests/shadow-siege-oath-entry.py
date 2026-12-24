"""Highlighted Oathbreaker fixed Story shortcut, real record and campaign safety."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    for width in [320,390]:
        page=b.new_page(viewport={'width':width,'height':720},is_mobile=True,has_touch=True)
        errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
        page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap();page.locator('[data-td-cell="11"]').tap();page.locator('nav [data-nav="home"]').tap()
        saved=page.evaluate("localStorage.getItem('play-earn-td-save-v1')");campaign=page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")
        page.get_by_role('button',name='Show 9 more tactical drills').tap()
        card=page.locator('.ss-oath-watch');expect(card).to_contain_text('GUARDIAN');expect(card.get_by_role('button',name='Play Oath Watch training')).to_be_visible()
        assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
        page.get_by_role('button',name='Play Oath Watch training').tap()
        assert page.evaluate('()=>game.td.fixedKit&&game.td.hero.type==="ren"&&game.td.scenario==="oathWatch"')
        expect(page.locator('#td-practice-detail')).to_have_text('0/4 charging boss hits')
        page.locator('nav [data-nav="games"]').tap();expect(card).to_be_visible()
        page.evaluate("""()=>{localStorage.setItem('play-earn-td-fixed-training-records-v1',JSON.stringify({'oathWatch:normal':{lives:15,maxLives:15}}));render()}""")
        expect(card).to_contain_text('Best shrine · 100%')
        page.get_by_role('button',name='Play Oath Watch training').tap()
        assert page.evaluate('()=>game.td.fixedKit&&game.td.hero.type==="ren"')
        assert page.evaluate("localStorage.getItem('play-earn-td-save-v1')")==saved
        assert page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")==campaign
        page.locator('nav [data-nav="home"]').tap();page.get_by_role('button',name='Resume saved battle').tap()
        assert page.evaluate('()=>game.td.towers[0].cell===11&&game.td.mode==="campaign"')
        assert not errors,errors
        page.close()
    b.close()
    print('Oathbreaker archived card, direct fixed Story Oath Watch, actual record and restored campaign at 320/390px.')
