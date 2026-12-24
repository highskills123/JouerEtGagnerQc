"""Aiko's actual progression exports and restores, preserving old and new heroes."""
import os,json
from pathlib import Path
from playwright.sync_api import expect,sync_playwright
seed=json.loads(Path(__file__).with_name('fixtures').joinpath('shadow-siege-v320-campaign.json').read_text())['campaign']
seed['heroes']['hana']={'xp':550,'gear':1}
seed['skills']['hana']={'attack':2,'magic':0,'support':1}
seed['heroes']['mira']={'xp':950,'gear':2}
seed['skills']['mira']={'attack':2,'magic':1,'support':1}
seed['heroes']['aiko']={'xp':720,'gear':2}
seed['skills']['aiko']={'attack':1,'magic':1,'support':0}
with sync_playwright() as p:
    b=p.chromium.launch(executable_path=os.environ['CHROMIUM_PATH'])
    def fresh():
        pg=b.new_page(viewport={'width':320,'height':720},is_mobile=True,has_touch=True)
        pg.goto(os.environ['SHADOW_SIEGE_URL'])
        return pg
    source=fresh();source.evaluate('seed=>localStorage.setItem("play-earn-td-campaign-v2",JSON.stringify(seed))',seed)
    source.reload();source.locator('[data-game="tower"]').tap();source.locator('[data-td-action="exportCampaign"]').tap()
    exported=source.get_by_label('Campaign backup text').input_value()
    assert json.loads(exported)['campaign']==seed
    dest=fresh();dest.locator('[data-game="tower"]').tap()
    for action in ['exportCampaign','showBackupReview']:dest.locator(f'[data-td-action="{action}"]').tap()
    dest.get_by_label('Paste campaign backup').fill(exported);dest.locator('[data-td-action="reviewCampaignBackup"]').tap()
    expect(dest.get_by_text('Backup verified',exact=True)).to_be_visible()
    for action in ['prepareCampaignRestore','confirmCampaignRestore']:dest.locator(f'[data-td-action="{action}"]').tap()
    expect(dest.get_by_text('Campaign restored.',exact=False)).to_be_visible()
    assert dest.evaluate('()=>JSON.parse(localStorage.getItem("play-earn-td-campaign-v2"))')==seed
    dest.reload();dest.locator('[data-game="tower"]').tap();dest.locator('[data-td-hero="aiko"]').tap()
    expect(dest.get_by_role('list',name='Aiko equipment')).to_be_visible()
    dest.locator('[data-td-action="exportCampaign"]').tap()
    assert json.loads(dest.get_by_label('Campaign backup text').input_value())==json.loads(exported)
    b.close()
    print('Aiko real export, validated restore, preserved ranks/skills and identical round trip verified.')
