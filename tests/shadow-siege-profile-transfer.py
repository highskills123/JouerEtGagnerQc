"""Profile directly opens the campaign transfer panel, without any save changes."""
import os,json
from pathlib import Path
from playwright.sync_api import expect,sync_playwright
seed=json.loads(Path(__file__).with_name('fixtures').joinpath('shadow-siege-v310-campaign.json').read_text())['campaign']
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    page=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto(os.environ['SHADOW_SIEGE_URL'])
    page.evaluate("seed=>localStorage.setItem('play-earn-td-campaign-v2',JSON.stringify(seed))",seed)
    page.locator('[data-game="tower"]').tap();page.locator('[data-td-map="0"]').tap();page.locator('[data-td-cell="11"]').tap()
    page.locator('nav [data-nav="profile"]').tap();before=page.evaluate('()=>({...localStorage})')
    panel=page.get_by_role('region',name='Shadow Siege progress')
    panel.get_by_role('button',name='Campaign backup / transfer').tap()
    backup=page.get_by_role('region',name='Campaign backup')
    expect(backup.get_by_role('button',name='Close backup')).to_have_attribute('aria-expanded','true')
    expect(backup.get_by_role('button',name='Close backup')).to_be_focused()
    field=backup.get_by_label('Campaign backup text');expect(field).to_be_visible()
    assert json.loads(field.input_value())['campaign']==seed
    assert page.evaluate('()=>({...localStorage})')==before
    backup.get_by_role('button',name='Check a backup').tap()
    backup.get_by_label('Paste campaign backup').fill(json.dumps({'format':'shadow-siege-campaign','version':1,'campaign':seed}))
    backup.get_by_role('button',name='Verify backup').tap()
    expect(backup.get_by_text('It will not be overwritten.',exact=False)).to_be_visible()
    expect(backup.get_by_role('button',name='Prepare restore')).to_have_count(0)
    assert page.evaluate('()=>({...localStorage})')==before
    assert not errors,errors
    b.close()
    print('Profile transfer opens actual verified backup, prevents overwriting existing campaign and battle.')
