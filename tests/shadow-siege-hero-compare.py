"""Compare six real hero kits with/without permanent bonuses, without writes."""
import os,json
from pathlib import Path
from playwright.sync_api import expect,sync_playwright
seed=json.loads(Path(__file__).with_name('fixtures').joinpath('shadow-siege-v380-campaign.json').read_text())['campaign']
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.evaluate('c=>localStorage.setItem("play-earn-td-campaign-v2",JSON.stringify(c))',seed);page.reload()
    page.locator('[data-game="tower"]').tap();before=page.evaluate('()=>({...localStorage})')
    panel=page.get_by_role('region',name='Hero comparison');toggle=panel.get_by_role('button',name='Compare all heroes');toggle.tap()
    expect(toggle).to_have_count(0);expect(panel.get_by_role('button',name='Hide hero comparison')).to_be_focused()
    cards=panel.locator('[data-td-hero-comparison]');expect(cards).to_have_count(7);expect(cards.locator('.td-unit-atlas')).to_have_count(7)
    hana=cards.filter(has_text='Hana');equipped=hana.inner_text()
    mode=panel.get_by_role('button',name='Base kit');mode.tap();expect(mode).to_be_focused();expect(mode).to_have_attribute('aria-pressed','true')
    assert equipped!=hana.inner_text()
    for id in page.evaluate('Object.keys(TowerDefense.HEROES)'):
        attrs=page.evaluate('id=>{const h=TowerDefense.HEROES[id],v=TowerDefense.heroCombatStats({type:id,level:1});return [v.attackDamage.toFixed(1),v.skillDamage.toFixed(1),v.skillCooldown.toFixed(1)+"s",h.range.toFixed(2)]}',id)
        expect(panel.locator(f'[data-td-hero-comparison="{id}"] .td-hero-compare-stats b')).to_have_text(attrs)
    page.locator('[data-td-hero="mira"]').tap()
    expect(panel.locator('[data-td-hero-comparison="mira"]')).to_contain_text('Selected')
    expect(mode).to_have_attribute('aria-pressed','true')
    assert page.evaluate('()=>({...localStorage})')==before
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
    panel.get_by_role('button',name='Hide hero comparison').tap();expect(cards).to_have_count(0)
    assert not errors,errors
    b.close()
    print('Seven hero comparison, exact base stats, real bonuses and retained mode without save writes.')
