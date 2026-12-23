"""Permanent loadout preview matches actual starting combat power without editing saves."""
import os,json
from pathlib import Path
from playwright.sync_api import expect,sync_playwright
seed=json.loads(Path(__file__).with_name('fixtures').joinpath('shadow-siege-v230-campaign.json').read_text())['campaign']
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.evaluate("(c)=>localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify(c))",seed);page.reload()
    page.locator('[data-game="tower"]').tap();preview=page.get_by_role('region',name='Selected hero combat preview')
    akira=page.locator('[data-td-hero="akira"]');expect(akira).to_have_attribute('aria-pressed','true')
    before=page.evaluate('()=>({...localStorage})')
    sora=page.locator('[data-td-hero="sora"]');sora.tap();expect(sora).to_be_focused();expect(sora).to_have_attribute('aria-pressed','true')
    expect(preview).to_contain_text('Sora');expect(preview).to_contain_text('equipped bonuses included')
    basic=page.locator('#td-loadout-basic').inner_text();skill=page.locator('#td-loadout-skill').inner_text();cool=page.locator('#td-loadout-cooldown').inner_text()
    assert page.evaluate('()=>({...localStorage})')==before
    page.locator('[data-td-map="0"]').tap()
    expect(page.locator('#td-hero-power')).to_have_text('Basic '+basic+' · Skill '+skill)
    assert page.evaluate('()=>TowerDefense.heroCombatStats(game.td.hero,game.td).skillCooldown.toFixed(1)+"s"')==cool
    assert not errors,errors
    b.close()
    print('Hero selection focus, actual permanent loadout combat preview and untouched saves verified.')
