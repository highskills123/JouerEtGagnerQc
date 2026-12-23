"""Enemy counter recommendations share the real scout rules and display base prices."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    page.locator('[data-td-map="0"]').tap();page.locator('[data-td-cell="11"]').tap();page.locator('[data-td-action="campaign"]').tap()
    before=page.evaluate('()=>({...localStorage})')
    codex=page.get_by_role('region',name='Enemy codex');codex.get_by_role('button',name='Open codex').tap()
    q=codex.get_by_role('searchbox',name='Search foes')
    for name,enemy,expected in [('Thorn Charger','thorncharger',['netter','frost']),('Briar Queen','briarqueen',['exorcist','hunter','prism']),('Glass Mender','glassmender',['obsidian','exorcist','prism'])]:
        q.fill(name)
        card=codex.locator(f'[data-codex-enemy="{enemy}"]');expand=card.locator('summary')
        assert expand.bounding_box()['height']>=44
        expand.tap();picks=card.locator('[data-counter-guardian]:visible')
        assert picks.evaluate_all('els=>els.map(e=>e.dataset.counterGuardian)')==expected
        for id in expected:
            p=card.locator(f'[data-counter-guardian="{id}"]')
            cost=page.evaluate('id=>TowerDefense.TOWERS[id].cost',id)
            expect(p).to_contain_text(f'{cost} gold')
            expect(p.locator('.td-unit-atlas')).to_have_count(1)
    q.fill('scout');expect(codex.locator('[data-codex-enemy="scout"] .td-enemy-counters')).to_have_count(0)
    assert page.evaluate('()=>({...localStorage})')==before
    codex.get_by_role('button',name='Close codex').tap();page.locator('[data-td-action="resume"]').tap()
    assert page.evaluate('()=>game.td.towers[0].cell===11')
    assert not errors,errors
    b.close()
    print('Actual scout counter rules, icons, prices, touch expansion and saved defense verified.')
