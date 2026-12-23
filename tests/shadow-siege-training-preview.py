"""Actual training kit and difficulty conditions match the preview and preserve campaign data."""
import os,json
from pathlib import Path
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    campaign=json.loads(Path(__file__).with_name('fixtures').joinpath('shadow-siege-v240-campaign.json').read_text())['campaign']
    campaign['talents']['wealth']=2;campaign['talents']['sanctuary']=2
    page.evaluate("(c)=>localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify(c))",campaign)
    page.locator('[data-game="tower"]').tap()
    page.locator('[data-td-hero="sora"]').tap()
    page.locator('[data-td-difficulty="hard"]').tap()
    region=page.get_by_role('region',name='Training Grounds');drill=region.locator('[data-td-drill="rimeForge"]')
    drill.tap();expect(drill).to_be_focused()
    preview=region.get_by_role('region',name='Training starting conditions')
    expect(preview).to_contain_text('Elite')
    expect(preview.locator('#td-training-gold')).to_have_text('2240')
    expect(preview.locator('#td-training-shrine')).to_have_text('14')
    expect(preview.locator('#td-training-hero')).to_contain_text('Sora')
    fixed=region.locator('[data-td-kit="fixed"]');fixed.tap();expect(fixed).to_be_focused()
    expect(preview.locator('#td-training-gold')).to_have_text('2200')
    expect(preview.locator('#td-training-shrine')).to_have_text('12')
    expect(preview.locator('#td-training-hero')).to_have_text('Yuki · Rank 1')
    before=page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")
    region.get_by_role('button',name='Start training').tap()
    expect(page.locator('#td-gold')).to_have_text('2200')
    expect(page.locator('#td-lives')).to_have_text('12/12')
    assert page.evaluate('()=>game.td.hero.type==="yuki"&&game.td.hero.rank===1&&game.td.difficulty==="hard"')
    assert page.evaluate("localStorage.getItem('play-earn-td-campaign-v2')")==before
    assert not errors,errors
    b.close()
    print('Training preview reflects actual hero, loadout bonuses, starting gold and shrine.')
