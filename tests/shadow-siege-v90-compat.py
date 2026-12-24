"""Synthetic campaigns exported by V90 through V420 survive an upgrade."""
import json
import os
from pathlib import Path
from playwright.sync_api import expect, sync_playwright

version=os.getenv('SHADOW_BACKUP_VERSION','90')
assert version in ['90','100','110','120','130','140','150','160','170','180','190','200','210','220','230','240','250','260','270','280','290','300','310','320','330','340','350','360','370','380','390','400','410','420']
fixture=Path(__file__).with_name('fixtures')/f'shadow-siege-v{version}-campaign.json'
export=fixture.read_text()
campaign=json.loads(export)['campaign']
url=os.getenv('SHADOW_SIEGE_URL','http://127.0.0.1:8765/')
with sync_playwright() as playwright:
    browser=playwright.chromium.launch(executable_path=os.getenv('CHROMIUM_PATH','/usr/bin/chromium'))
    errors=[]
    def fresh():
        page=browser.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
        page.on('pageerror',lambda error: errors.append(str(error)))
        page.goto(url)
        open_game(page)
        return page
    def open_game(page):
        for selector in ('nav [data-nav="games"]','[data-game="tower"]'):
            page.locator(selector).tap()
    def check_backup(page):
        for action in ('exportCampaign','showBackupReview'):
            page.locator(f'[data-td-action="{action}"]').tap()
        page.get_by_label('Paste campaign backup').fill(export)
        page.locator('[data-td-action="reviewCampaignBackup"]').tap()
        expect(page.get_by_text('Backup verified',exact=True)).to_be_visible()
    source_key='play-earn-td-campaign-v2'
    page=fresh()
    locked=page.locator('[data-td-map="3"]')
    expect(locked).to_be_disabled()
    page.evaluate("() => localStorage.setItem('test-arcade-balance','14')")
    snapshot=page.evaluate("() => ({...localStorage})")
    check_backup(page)
    for action in ('prepareCampaignRestore','confirmCampaignRestore'):
        page.locator(f'[data-td-action="{action}"]').tap()
    expect(page.get_by_text('Campaign restored.',exact=False)).to_be_visible()
    changed=page.evaluate("() => ({...localStorage})")
    assert json.loads(changed.pop(source_key))==campaign and snapshot==changed
    page.reload()
    open_game(page)
    expect(locked).to_be_enabled()
    if version=='160':
        expect(page.locator('[data-td-map="12"]')).to_be_enabled()
        expect(page.locator('.td-map-progress')).to_contain_text('12/24 cleared')
    if version in ['170','180','190']:
        expect(page.locator('[data-td-map="12"]')).to_be_enabled()
        expect(page.locator('.td-map-progress')).to_contain_text('13/24 cleared')
    if version=='180':
        expect(page.locator('[data-td-hero="sora"]')).to_be_visible()
        assert 'sora' not in campaign['heroes'] and campaign['survival']['normal']==47
    expect(page.get_by_role('list',name='Akira equipment')).to_contain_text('Epic · +3 power')
    if version=='420':
        expect(page.locator('[data-td-map="23"]')).to_be_enabled()
        expect(page.locator('.td-map-progress')).to_contain_text('24/24 cleared')
        assert campaign['records']['23:normal']['stars']==3 and campaign['records']['23:hard']['stars']==3
        assert campaign['heroes']['aiko']=={'xp':13500,'gear':4} and campaign['skills']['aiko']=={'attack':4,'magic':4,'support':3}
        assert campaign['survival']['normal']==400 and any(item['id']=='aiko-v410-synthetic-amulet' and item['protected'] for item in campaign['loot'])
        page.locator('[data-td-hero="aiko"]').tap();expect(page.get_by_role('list',name='Aiko equipment')).to_be_visible()
        page.locator('[data-td-hero="akira"]').tap()
    if version=='410':
        expect(page.locator('[data-td-map="23"]')).to_be_enabled()
        expect(page.locator('[data-td-map="23"]')).to_contain_text('Not cleared')
        expect(page.locator('.td-map-progress')).to_contain_text('23/24 cleared')
        assert campaign['records']['22:normal']['stars']==3 and campaign['records']['22:hard']['stars']==3
        assert campaign['heroes']['aiko']=={'xp':11200,'gear':4} and campaign['skills']['aiko']=={'attack':4,'magic':4,'support':2}
        assert campaign['survival']['normal']==375 and any(item['id']=='aiko-v410-synthetic-amulet' and item['protected'] for item in campaign['loot'])
        page.locator('[data-td-hero="aiko"]').tap();expect(page.get_by_role('list',name='Aiko equipment')).to_be_visible()
        page.locator('[data-td-hero="akira"]').tap()
    if version=='400':
        expect(page.locator('[data-td-map="22"]')).to_be_enabled()
        expect(page.locator('.td-map-progress')).to_contain_text('23/24 cleared')
        assert campaign['records']['22:normal']['stars']==3 and campaign['records']['22:hard']['stars']==3
        assert campaign['heroes']['mira']=={'xp':9200,'gear':4} and campaign['skills']['mira']=={'attack':4,'magic':3,'support':2}
        assert campaign['survival']['normal']==350 and 'aiko' not in campaign['heroes'] and 'aiko' not in campaign['skills']
        page.locator('[data-td-hero="mira"]').tap();expect(page.get_by_role('list',name='Mira equipment')).to_be_visible()
        page.locator('[data-td-hero="akira"]').tap()
    if version=='390':
        expect(page.locator('[data-td-map="22"]')).to_be_enabled()
        expect(page.locator('[data-td-map="22"]')).to_contain_text('Not cleared')
        expect(page.locator('.td-map-progress')).to_contain_text('22/24 cleared')
        assert campaign['heroes']['mira']=={'xp':6200,'gear':3} and campaign['skills']['mira']=={'attack':3,'magic':2,'support':2}
        assert campaign['survival']['normal']==325 and '22:normal' not in campaign['records']
        page.locator('[data-td-hero="mira"]').tap();expect(page.get_by_role('list',name='Mira equipment')).to_be_visible()
        page.locator('[data-td-hero="akira"]').tap()
    if version=='380':
        expect(page.locator('[data-td-map="21"]')).to_be_enabled()
        expect(page.locator('.td-map-progress')).to_contain_text('22/24 cleared')
        assert campaign['records']['21:nightmare']['stars']==3 and campaign['survival']['normal']==300
        assert campaign['heroes']['hana']=={'xp':12500,'gear':4} and campaign['skills']['hana']=={'attack':4,'magic':4,'support':3}
        assert 'mira' not in campaign['heroes'] and 'mira' not in campaign['skills']
        page.locator('[data-td-hero="hana"]').tap()
        expect(page.get_by_role('list',name='Hana equipment')).to_be_visible()
        page.locator('[data-td-hero="akira"]').tap()
    if version=='370':
        expect(page.locator('[data-td-map="21"]')).to_be_enabled()
        expect(page.locator('.td-map-progress')).to_contain_text('22/24 cleared')
        assert campaign['records']['21:normal']['stars']==3 and campaign['records']['21:hard']['stars']==3
        assert campaign['heroes']['hana']=={'xp':10000,'gear':4} and campaign['skills']['hana']=={'attack':4,'magic':3,'support':3}
        assert campaign['survival']['normal']==275
        page.locator('[data-td-hero="hana"]').tap()
        expect(page.get_by_role('list',name='Hana equipment')).to_be_visible()
        page.locator('[data-td-hero="akira"]').tap()
    if version=='360':
        expect(page.locator('[data-td-map="21"]')).to_be_enabled()
        expect(page.locator('[data-td-map="21"]')).to_contain_text('Not cleared')
        expect(page.locator('.td-map-progress')).to_contain_text('21/24 cleared')
        assert campaign['records']['20:nightmare']['stars']==3
        assert campaign['heroes']['hana']=={'xp':8000,'gear':4} and campaign['skills']['hana']=={'attack':4,'magic':3,'support':2}
        assert campaign['survival']['normal']==260
        page.locator('[data-td-hero="hana"]').tap()
        expect(page.get_by_role('list',name='Hana equipment')).to_be_visible()
        page.locator('[data-td-hero="akira"]').tap()
    if version=='350':
        expect(page.locator('[data-td-map="20"]')).to_be_enabled()
        expect(page.locator('[data-td-map="21"]')).to_be_enabled()
        expect(page.locator('[data-td-map="21"]')).to_contain_text('Not cleared')
        expect(page.locator('.td-map-progress')).to_contain_text('21/24 cleared')
        assert campaign['records']['20:normal']['stars']==3 and campaign['records']['20:hard']['stars']==3
        assert campaign['heroes']['hana']=={'xp':6200,'gear':4} and campaign['skills']['hana']=={'attack':4,'magic':2,'support':2}
        assert campaign['survival']['normal']==245
        page.locator('[data-td-hero="hana"]').tap()
        expect(page.get_by_role('list',name='Hana equipment')).to_be_visible()
        page.locator('[data-td-hero="akira"]').tap()
    if version=='340':
        expect(page.locator('[data-td-map="20"]')).to_be_enabled()
        expect(page.locator('[data-td-map="20"]')).to_contain_text('Not cleared')
        expect(page.locator('.td-map-progress')).to_contain_text('20/24 cleared')
        assert campaign['heroes']['hana']=={'xp':4000,'gear':4} and campaign['skills']['hana']=={'attack':3,'magic':2,'support':1}
        assert campaign['survival']['normal']==225 and '20:normal' not in campaign['records']
        page.locator('[data-td-hero="hana"]').tap()
        expect(page.get_by_role('list',name='Hana equipment')).to_be_visible()
        page.locator('[data-td-hero="akira"]').tap()
    if version=='330':
        expect(page.locator('[data-td-map="19"]')).to_be_enabled()
        expect(page.locator('.td-map-progress')).to_contain_text('20/24 cleared')
        assert campaign['heroes']['hana']=={'xp':2600,'gear':3} and campaign['skills']['hana']=={'attack':2,'magic':1,'support':2}
        assert campaign['records']['19:nightmare']['stars']==3 and campaign['survival']['normal']==201
        page.locator('[data-td-hero="hana"]').tap()
        expect(page.get_by_role('list',name='Hana equipment')).to_be_visible()
        page.locator('[data-td-hero="akira"]').tap()
    if version=='320':
        expect(page.locator('[data-td-map="19"]')).to_be_enabled()
        expect(page.locator('.td-map-progress')).to_contain_text('20/24 cleared')
        assert 'hana' not in campaign['heroes']
        assert campaign['heroes']['sora']=={'xp':12500,'gear':4} and campaign['survival']['normal']==188
        assert campaign['records']['19:hard']['stars']==3
        expect(page.locator('[data-td-hero="hana"]')).to_be_visible()
        page.locator('[data-td-hero="sora"]').tap()
        expect(page.get_by_role('list',name='Sora equipment')).to_contain_text('Legendary')
        page.locator('[data-td-hero="akira"]').tap()
    if version=='310':
        expect(page.locator('[data-td-map="19"]')).to_be_enabled()
        expect(page.locator('[data-td-map="19"]')).to_contain_text('Not cleared')
        expect(page.locator('.td-map-progress')).to_contain_text('19/24 cleared')
        assert campaign['heroes']['sora']=={'xp':11400,'gear':4} and campaign['survival']['normal']==175
        assert campaign['records']['18:nightmare']['stars']==3
        page.locator('[data-td-hero="sora"]').tap()
        expect(page.get_by_role('list',name='Sora equipment')).to_contain_text('Legendary')
        page.locator('[data-td-hero="akira"]').tap()
    if version=='300':
        expect(page.locator('[data-td-map="18"]')).to_be_enabled()
        expect(page.locator('.td-map-progress')).to_contain_text('19/24 cleared')
        assert campaign['heroes']['sora']=={'xp':10500,'gear':4} and campaign['survival']['normal']==162
        assert campaign['records']['18:hard']['stars']==3
        page.locator('[data-td-hero="sora"]').tap()
        expect(page.get_by_role('list',name='Sora equipment')).to_contain_text('Legendary')
        page.locator('[data-td-hero="akira"]').tap()
    if version=='290':
        expect(page.locator('[data-td-map="18"]')).to_be_enabled()
        expect(page.locator('[data-td-map="18"]')).to_contain_text('Not cleared')
        expect(page.locator('.td-map-progress')).to_contain_text('18/24 cleared')
        assert campaign['heroes']['sora']=={'xp':9510,'gear':4} and campaign['survival']['normal']==150
        assert campaign['records']['17:hard']['stars']==3
        page.locator('[data-td-hero="sora"]').tap()
        expect(page.get_by_role('list',name='Sora equipment')).to_contain_text('Legendary')
        page.locator('[data-td-hero="akira"]').tap()
    if version=='280':
        expect(page.locator('[data-td-map="17"]')).to_be_enabled()
        expect(page.locator('[data-td-map="17"]')).to_contain_text('Not cleared')
        expect(page.locator('.td-map-progress')).to_contain_text('17/24 cleared')
        assert campaign['heroes']['sora']=={'xp':8640,'gear':4} and campaign['survival']['normal']==139
        assert campaign['records']['16:nightmare']['stars']==3
        page.locator('[data-td-hero="sora"]').tap()
        expect(page.get_by_role('list',name='Sora equipment')).to_contain_text('Legendary')
        page.locator('[data-td-hero="akira"]').tap()
    if version=='270':
        expect(page.locator('[data-td-map="16"]')).to_be_enabled()
        expect(page.locator('.td-map-progress')).to_contain_text('17/24 cleared')
        assert campaign['heroes']['sora']=={'xp':7810,'gear':4} and campaign['survival']['normal']==128
        assert campaign['records']['16:hard']['stars']==3
        page.locator('[data-td-hero="sora"]').tap()
        expect(page.get_by_role('list',name='Sora equipment')).to_contain_text('Legendary')
        page.locator('[data-td-hero="akira"]').tap()
    if version=='260':
        expect(page.locator('[data-td-map="16"]')).to_be_enabled()
        expect(page.locator('[data-td-map="16"]')).to_contain_text('Not cleared')
        expect(page.locator('.td-map-progress')).to_contain_text('16/24 cleared')
        assert campaign['heroes']['sora']=={'xp':7040,'gear':4} and campaign['survival']['normal']==117
        assert campaign['records']['15:nightmare']['stars']==3
        page.locator('[data-td-hero="sora"]').tap()
        expect(page.get_by_role('list',name='Sora equipment')).to_contain_text('Legendary')
        page.locator('[data-td-hero="akira"]').tap()
    if version=='250':
        expect(page.locator('[data-td-map="15"]')).to_be_enabled()
        expect(page.locator('.td-map-progress')).to_contain_text('16/24 cleared')
        assert campaign['heroes']['sora']=={'xp':6320,'gear':4} and campaign['survival']['normal']==109
        assert campaign['records']['15:hard']['stars']==3
        page.locator('[data-td-hero="sora"]').tap()
        expect(page.get_by_role('list',name='Sora equipment')).to_contain_text('Legendary')
        page.locator('[data-td-hero="akira"]').tap()
    if version=='240':
        expect(page.locator('[data-td-map="15"]')).to_be_enabled()
        expect(page.locator('.td-map-progress')).to_contain_text('16/24 cleared')
        assert campaign['heroes']['sora']=={'xp':5550,'gear':4} and campaign['survival']['normal']==100
        assert campaign['records']['15:normal']['stars']==3
        page.locator('[data-td-hero="sora"]').tap()
        expect(page.get_by_role('list',name='Sora equipment')).to_contain_text('Legendary')
        page.locator('[data-td-hero="akira"]').tap()
    if version=='230':
        expect(page.locator('[data-td-map="15"]')).to_be_enabled()
        expect(page.locator('.td-map-progress')).to_contain_text('15/24 cleared')
        assert campaign['heroes']['sora']=={'xp':4720,'gear':4} and campaign['survival']['normal']==91
        assert campaign['records']['14:hard']['stars']==3
        page.locator('[data-td-hero="sora"]').tap()
        expect(page.get_by_role('list',name='Sora equipment')).to_contain_text('Legendary')
        page.locator('[data-td-hero="akira"]').tap()
    if version=='220':
        expect(page.locator('[data-td-map="14"]')).to_be_enabled()
        expect(page.locator('.td-map-progress')).to_contain_text('15/24 cleared')
        assert campaign['heroes']['sora']=={'xp':4060,'gear':3} and campaign['survival']['normal']==83
        page.locator('[data-td-hero="sora"]').tap()
        expect(page.get_by_role('list',name='Sora equipment')).to_contain_text('Legendary')
        page.locator('[data-td-hero="akira"]').tap()
    if version=='210':
        expect(page.locator('[data-td-map="14"]')).to_be_enabled()
        expect(page.locator('.td-map-progress')).to_contain_text('14/24 cleared')
        assert campaign['heroes']['sora']=={'xp':3200,'gear':3} and campaign['survival']['normal']==70
        page.locator('[data-td-hero="sora"]').tap()
        expect(page.get_by_role('list',name='Sora equipment')).to_contain_text('Legendary')
        page.locator('[data-td-hero="akira"]').tap()
    if version=='200':
        expect(page.locator('.td-map-progress')).to_contain_text('14/24 cleared')
        expect(page.locator('[data-td-map="13"]')).to_contain_text('Best: 14/15')
        assert campaign['heroes']['sora']=={'xp':2500,'gear':3} and campaign['survival']['normal']==61
        page.locator('[data-td-hero="sora"]').tap()
        expect(page.get_by_role('list',name='Sora equipment')).to_contain_text('Legendary')
        page.locator('[data-td-hero="akira"]').tap()
    if version=='190':
        expect(page.locator('[data-td-map="13"]')).to_be_enabled()
        assert campaign['heroes']['sora']=={'xp':1520,'gear':2} and campaign['survival']['normal']==53
        page.locator('[data-td-hero="sora"]').tap()
        expect(page.get_by_role('list',name='Sora equipment')).to_contain_text('Amulet')
        expect(page.get_by_role('list',name='Sora equipment')).to_contain_text('Legendary')
        page.locator('[data-td-hero="akira"]').tap()
    expect(page.locator('[data-td-action="resume"]')).to_have_count(0)
    page.locator('[data-td-action="exportCampaign"]').tap()
    assert json.loads(page.get_by_label('Campaign backup text').input_value())==json.loads(export)

    occupied=fresh()
    occupied.locator('[data-td-map="0"]').tap()
    occupied.locator('[data-td-action="campaign"]').tap()
    original=occupied.evaluate("() => ({...localStorage})")
    assert source_key not in original and 'play-earn-td-save-v1' in original
    check_backup(occupied)
    expect(occupied.get_by_text('It will not be overwritten.',exact=False)).to_be_visible()
    expect(occupied.locator('[data-td-action="prepareCampaignRestore"]')).to_have_count(0)
    assert occupied.evaluate("() => ({...localStorage})")==original and not errors,errors
    browser.close()
    print(f'V{version} export imports into a clean game, survives reload, and cannot overwrite a battle.')
