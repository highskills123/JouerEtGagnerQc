"""Boss trial records use local fixed-kit results, are read-only, and preserve shortcuts."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    feature=page.get_by_role('region',name='Shadow Siege')
    expect(feature.locator('.ss-trial-overview')).to_contain_text('0/17 boss trials cleared')
    page.evaluate("""()=>{localStorage.setItem('play-earn-td-fixed-training-records-v1',JSON.stringify({'archiveTrial:normal':{lives:12,maxLives:15},'clockworkTrial:normal':{lives:15,maxLives:15},'astralTrial:normal':{lives:9,maxLives:15},'mistTrial:normal':{lives:12,maxLives:15},'mirrors:normal':{lives:15,maxLives:15},'tempestTrial:hard':{lives:12,maxLives:12}}));localStorage.setItem('play-earn-td-training-records-v1',JSON.stringify({'sovereignTrial:normal':{lives:15,maxLives:15}}));}""")
    before=page.evaluate('()=>({...localStorage})')
    page.reload()
    expect(feature.locator('.ss-trial-overview')).to_contain_text('5/17 boss trials cleared')
    toggle=feature.get_by_role('button',name='Show 10 more boss trials');toggle.tap()
    expect(feature.locator('#ss-record-emberglassTrial')).to_have_text('Not cleared')
    expect(feature.locator('#ss-record-archiveTrial')).to_have_text('Best shrine · 80%')
    expect(feature.locator('#ss-record-clockworkTrial')).to_have_text('Best shrine · 100%')
    expect(feature.locator('#ss-record-astralTrial')).to_have_text('Best shrine · 60%')
    expect(feature.locator('#ss-record-mistTrial')).to_have_text('Best shrine · 80%')
    expect(feature.locator('#ss-record-mirrors')).to_have_text('Best shrine · 100%')
    expect(feature.locator('#ss-record-sovereignTrial')).to_have_text('Not cleared')
    expect(feature.locator('#ss-record-tempestTrial')).to_have_text('Not cleared')
    page.locator('nav [data-nav="games"]').tap()
    expect(feature.locator('.ss-trial-overview')).to_contain_text('5/17')
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
    assert page.evaluate('()=>({...localStorage})')==before
    feature.get_by_role('button',name='Play astral challenge').tap()
    expect(page.locator('#td-gold')).to_have_text('1600')
    assert page.evaluate('()=>({...localStorage})')==before
    assert not errors,errors
    b.close()
    print('Seventeen featured challenge records, fixed kit distinction, real scores and no save mutation verified.')
