"""Home and Arcade shortcuts keep campaign checkpoints separate from trials."""
import os
from playwright.sync_api import expect, sync_playwright
with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=browser.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[]
    page.on('pageerror',lambda error:errors.append(str(error)))
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    feature=page.get_by_role('region',name='Shadow Siege')
    toggle=feature.get_by_role('button',name='Show 10 more boss trials')
    expect(toggle).to_have_attribute('aria-expanded','false')
    expect(feature.get_by_role('button',name='Play boss challenge')).to_have_count(0)
    toggle.tap();expect(toggle).to_have_count(0)
    expect(feature.get_by_role('button',name='Hide older boss trials')).to_be_focused()
    trial=feature.get_by_role('button',name='Play boss challenge')
    storm=feature.get_by_role('button',name='Play storm challenge')
    jade=feature.get_by_role('button',name='Play jade challenge')
    astral=feature.get_by_role('button',name='Play astral challenge')
    assert astral.bounding_box()['height']>=44
    clockwork=feature.get_by_role('button',name='Play clockwork challenge')
    assert clockwork.bounding_box()['height']>=44
    archive=feature.get_by_role('button',name='Play archive challenge')
    assert archive.bounding_box()['height']>=44
    mist=feature.get_by_role('button',name='Play mist challenge')
    assert mist.bounding_box()['height']>=44
    resume=feature.get_by_role('button',name='Resume saved battle')
    open_game=feature.get_by_role('button',name='Open Shadow Siege')
    assert trial.bounding_box()['height']>=44 and storm.bounding_box()['height']>=44 and jade.bounding_box()['height']>=44
    expect(resume).to_have_count(0)
    trial.tap()
    assert page.evaluate('() => game.td.quickTrial && game.td.towers.length===2')
    expect(page.locator('#td-wave')).to_have_text('0/3')
    assert page.evaluate("() => !localStorage.getItem('play-earn-td-save-v1')")
    page.locator('nav [data-nav="home"]').tap()
    open_game.tap()
    page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-cell="11"]').tap()
    page.locator('nav [data-nav="home"]').tap()
    expect(feature.get_by_text('Saved battle available',exact=False)).to_contain_text('Sakura Gate · Wave 1')
    assert resume.bounding_box()['height']>=44
    assert page.evaluate("() => document.documentElement.scrollWidth===innerWidth")
    before=page.evaluate('() => ({...localStorage})')
    trial.tap()
    assert page.evaluate('() => game.td.mode==="practice" && game.td.quickTrial')
    assert page.evaluate('() => ({...localStorage})')==before
    page.locator('nav [data-nav="games"]').tap()
    expect(feature).to_be_visible()
    storm.tap()
    assert page.evaluate('() => game.td.scenario==="tempestTrial" && game.td.quickTrial')
    assert page.evaluate('() => ({...localStorage})')==before
    page.locator('nav [data-nav="games"]').tap()
    jade.tap()
    assert page.evaluate('() => game.td.scenario==="sovereignTrial" && game.td.quickTrial')
    expect(page.locator('#td-gold')).to_have_text('1470')
    assert page.evaluate('() => ({...localStorage})')==before
    page.locator('nav [data-nav="games"]').tap()
    mist.tap()
    assert page.evaluate('() => game.td.scenario==="mistTrial" && game.td.quickTrial')
    expect(page.locator('#td-gold')).to_have_text('1570')
    assert page.evaluate('() => ({...localStorage})')==before
    page.locator('nav [data-nav="games"]').tap()
    archive.tap()
    assert page.evaluate('() => game.td.scenario==="archiveTrial" && game.td.quickTrial')
    expect(page.locator('#td-gold')).to_have_text('1825')
    assert page.evaluate('() => ({...localStorage})')==before
    page.locator('nav [data-nav="games"]').tap()
    clockwork.tap()
    assert page.evaluate('() => game.td.scenario==="clockworkTrial" && game.td.quickTrial')
    expect(page.locator('#td-gold')).to_have_text('1680')
    assert page.evaluate('() => ({...localStorage})')==before
    page.locator('nav [data-nav="games"]').tap()
    astral.tap()
    assert page.evaluate('() => game.td.scenario==="astralTrial" && game.td.quickTrial')
    expect(page.locator('#td-gold')).to_have_text('1600')
    assert page.evaluate('() => ({...localStorage})')==before
    page.locator('nav [data-nav="games"]').tap()
    resume.tap()
    assert page.evaluate('() => game.td.mode==="campaign" && game.td.towers[0].cell===11 && game.td.phase==="build"')
    assert page.evaluate('() => ({...localStorage})')==before
    # A gone checkpoint must not start a fresh campaign on accident.
    page.locator('nav [data-nav="home"]').tap()
    page.evaluate("() => ['play-earn-td-save-v1','play-earn-td-save-backup-v1'].forEach(k => localStorage.removeItem(k))")
    resume.tap()
    assert page.evaluate('() => game.type==="tower" && game.td===null')
    expect(page.locator('#ss-hub-title')).to_be_focused()
    assert not errors,errors
    browser.close()
    print("Featured shortcuts launch the boss trial and restore the saved formation, no campaign or arcade reward changes.")
