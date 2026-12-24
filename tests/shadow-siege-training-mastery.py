"""Profile training mastery uses actual fixed Story records only."""
import os
from playwright.sync_api import expect,sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL']);page.locator('nav [data-nav="profile"]').tap()
    panel=page.get_by_role('region',name='Training mastery')
    expect(panel).to_contain_text('0/43 drills cleared');expect(panel).to_contain_text('0 perfect')
    for name,total in [('Basics',4),('Tactics',24),('Bosses',15)]:
        bar=panel.get_by_role('progressbar',name='Training '+name+' cleared')
        expect(bar).to_have_attribute('aria-valuemax',str(total));expect(bar).to_have_attribute('aria-valuenow','0')
    page.evaluate("""()=>{localStorage.setItem('play-earn-td-fixed-training-records-v1',JSON.stringify({'mixed:normal':{lives:15,maxLives:15},'undertowRelay:normal':{lives:15,maxLives:15},'abyssTrial:normal':{lives:12,maxLives:15},'rush:hard':{lives:12,maxLives:12}}));localStorage.setItem('play-earn-td-training-records-v1',JSON.stringify({'shields:normal':{lives:15,maxLives:15}}))}""")
    page.reload();page.locator('nav [data-nav="profile"]').tap()
    before=page.evaluate('()=>({...localStorage})')
    expect(panel).to_contain_text('3/43 drills cleared');expect(panel).to_contain_text('2 perfect')
    for name in ['Basics','Tactics','Bosses']:
        expect(panel.get_by_role('progressbar',name='Training '+name+' cleared')).to_have_attribute('aria-valuenow','1')
    assert page.evaluate('()=>({...localStorage})')==before
    assert page.evaluate('()=>document.documentElement.scrollWidth===innerWidth')
    assert not errors,errors
    b.close()
    print('Training mastery actual separate fixed Story records, category meters, perfect counts and no writes.')
