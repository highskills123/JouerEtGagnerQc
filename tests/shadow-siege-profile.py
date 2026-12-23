"""App profile displays true local campaign stats and restores a saved formation."""
import os,json
from pathlib import Path
from playwright.sync_api import expect,sync_playwright
seed=json.loads(Path(__file__).with_name('fixtures').joinpath('shadow-siege-v120-campaign.json').read_text())['campaign']
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    profile=page.locator('nav [data-nav="profile"]')
    profile.tap()
    panel=page.get_by_role('region',name='Shadow Siege progress')
    expect(panel.get_by_role('progressbar',name='Campaign realms cleared')).to_have_attribute('aria-valuenow','0')
    for name in ['Story','Elite','Nightmare']:
        expect(panel.get_by_role('progressbar',name=name+' realms cleared')).to_have_attribute('aria-valuenow','0')
    expect(panel.get_by_role('button',name='Resume saved battle')).to_have_count(0)
    page.evaluate("(campaign)=>localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify(campaign))",seed)
    page.reload();profile.tap()
    before=page.evaluate('()=>({...localStorage})')
    expect(panel.get_by_role('progressbar',name='Campaign realms cleared')).to_have_attribute('aria-valuenow','3')
    for key,name in [('normal','Story'),('hard','Elite'),('nightmare','Nightmare')]:
        expected=sum(1 for record in seed['records'] if record.endswith(':'+key))
        bar=panel.get_by_role('progressbar',name=name+' realms cleared')
        expect(bar).to_have_attribute('aria-valuenow',str(expected))
        expect(bar).to_have_attribute('aria-valuemax','21')
    expect(panel.locator('.ss-profile-stats')).to_contain_text('8Campaign stars')
    expect(panel.locator('.ss-profile-stats')).to_contain_text('19Best survival wave')
    assert panel.locator('.ss-profile-heroes span').count()==5
    assert page.evaluate('document.documentElement.scrollWidth===innerWidth')
    assert page.evaluate('()=>({...localStorage})')==before
    panel.get_by_role('button',name='Open Shadow Siege').tap()
    page.locator('[data-td-map="0"]').tap()
    page.locator('[data-td-cell="11"]').tap()
    profile.tap()
    expect(panel.locator('.ss-profile-save')).to_have_text('Sakura Gate · Wave 1')
    snapshot=page.evaluate('()=>({...localStorage})')
    panel.get_by_role('button',name='Resume saved battle').tap()
    assert page.evaluate('()=>game.td.mode==="campaign"&&game.td.towers[0].cell===11')
    assert page.evaluate('()=>({...localStorage})')==snapshot
    assert not errors,errors
    b.close()
    print('Profile local campaign progress, hero ranks and checkpoint shortcut verified.')
