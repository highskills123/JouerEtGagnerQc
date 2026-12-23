"""Terrain forecast uses actual campaign wave roster, including locked realms and no save writes."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('[data-game="tower"]').tap()
    before=page.evaluate('()=>({...localStorage})')
    page.locator('[data-td-action="terrainBrief"]').tap()
    for _ in range(15):page.locator('[data-td-action="briefNext"]').tap()
    roster=page.get_by_role('region',name='Campaign enemy roster');button=roster.get_by_role('button',name='Show enemy roster',exact=False)
    button.tap();expect(roster.get_by_role('button',name='Hide enemy roster')).to_be_focused()
    expect(roster.locator('[data-realm-enemy="lattice"]')).to_contain_text('3 total · Wave 7–21')
    expected=page.evaluate("()=>{const TD=TowerDefense,m=new Map();for(let w=1;w<=28;w++)for(const k of TD.waveQueue(w,15))if(!TD.isBoss(k))m.set(k,(m.get(k)||0)+1);return [...m]}")
    expect(roster.locator('li')).to_have_count(len(expected))
    for kind,count in expected:expect(roster.locator(f'[data-realm-enemy="{kind}"]')).to_contain_text(str(count)+' total')
    page.locator('[data-td-action="briefPrev"]').tap();expect(roster.locator('[data-realm-enemy="ink"]')).to_be_visible()
    roster.get_by_role('button',name='Hide enemy roster').tap();expect(roster.locator('li')).to_have_count(0)
    assert page.evaluate('()=>({...localStorage})')==before
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
    assert not errors,errors
    b.close()
    print('Full actual enemy roster, wave counts, locked map preview and save safety verified.')
