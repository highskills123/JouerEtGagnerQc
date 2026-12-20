"""Read-only, account-free campaign export on a mobile viewport."""
import json
import os
from playwright.sync_api import expect, sync_playwright

URL = os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/")
with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    page = browser.new_page(viewport={"width":390,"height":844},is_mobile=True,has_touch=True)
    errors = []
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.goto(URL)
    def tower():
        for selector in ('nav [data-nav="games"]', '[data-game="tower"]'):
            page.locator(selector).tap()
    data = {
        'records':{'0:normal':{'lives':12,'maxLives':15,'stars':3,'private':'not included'}},
        'talents':{'power':1,'wealth':0,'sanctuary':0}, 'spent':2,
        'heroes':{'akira':{'xp':340,'gear':1}}, 'skills':{'akira':{'attack':1}},
        'loot':[{'id':'craft-mock-0','slot':'Ring','tier':1,'owner':'akira','protected':True,'secret':'skip'}],
        'shards':14, 'survival':{'normal':9},
        'quests':{'a':{'stamp':'all','kills':5010,'claimed':{'6':True}}},
        'account':'private-account', 'arcadeCoins':999,
    }
    page.evaluate("""d => {
        localStorage.setItem('play-earn-td-campaign-v2', JSON.stringify(d));
        localStorage.setItem('play-earn-td-save-v1', JSON.stringify(TowerDefense.checkpoint(TowerDefense.create(0))));
        localStorage.setItem('test-arcade-balance', '777');
    }""", data)
    tower()
    before = page.evaluate('() => ({...localStorage})')
    button = page.locator('[data-td-action="exportCampaign"]')
    field = page.get_by_label('Campaign backup text')
    expect(field).to_have_count(0)
    button.tap()
    expect(field).to_be_visible()
    encoded = field.input_value()
    assert 'private' not in encoded and '777' not in encoded and 'arcadeCoins' not in encoded
    backup = json.loads(encoded)
    assert set(backup) == {'format', 'version', 'campaign'}
    assert backup['format'] == 'shadow-siege-campaign' and backup['version'] == 1
    campaign = backup['campaign']
    assert campaign['records']['0:normal'] == {'lives':12,'maxLives':15,'stars':3}
    assert campaign['heroes']['akira'] == {'xp':340,'gear':1}
    assert campaign['skills']['akira']['attack'] == 1 and campaign['shards'] == 14
    assert campaign['loot'][0] == {'id':'craft-mock-0','slot':'Ring','tier':1,'owner':'akira','protected':True}
    assert campaign['survival']['normal'] == 9 and campaign['quests']['a']['claimed'] == {'6':True}
    page.locator('[data-td-action="selectExport"]').tap()
    expect(field).to_be_focused()
    assert field.evaluate('(f) => f.selectionStart===0 && f.selectionEnd===f.value.length')
    button.tap()
    expect(field).to_have_count(0)
    expect(page.locator('[data-td-action="resume"]')).to_be_visible()
    assert page.evaluate('() => ({...localStorage})') == before
    page.evaluate("""() => {
        localStorage.removeItem('play-earn-td-campaign-v2');
        localStorage.setItem('play-earn-td-campaign-v1','{"0":12}');
    }""")
    page.reload()
    tower()
    button.tap()
    assert json.loads(field.input_value())['campaign']['records']['0:normal']['stars'] == 3
    assert page.evaluate("() => localStorage.getItem('play-earn-td-campaign-v2')") is None
    assert not errors, errors
    browser.close()
    print("Campaign export preserves progression, is selectable and read-only, and excludes battle and arcade data.")
