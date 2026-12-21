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
    copy = page.get_by_role('button', name='Copy campaign backup')
    feedback = page.locator('#td-copy-result')
    page.evaluate("""() => Object.defineProperty(navigator,'clipboard',{configurable:true,value:{
      writeText: async value => {window.copiedCampaign=value;}
    }})""")
    assert page.evaluate("() => window.copiedCampaign===undefined")
    copy.tap()
    expect(feedback).to_contain_text('Campaign backup copied')
    expect(copy).to_be_focused()
    assert page.evaluate("() => window.copiedCampaign")==encoded
    page.evaluate("() => navigator.clipboard.writeText=async () => {throw new Error('blocked');}")
    copy.tap()
    expect(feedback).to_contain_text('Automatic copy was unavailable')
    expect(field).to_be_focused()
    assert field.evaluate('(f) => f.selectionStart===0 && f.selectionEnd===f.value.length')
    page.evaluate("""() => {
      Object.defineProperty(navigator,'clipboard',{configurable:true,value:undefined});
      document.execCommand = cmd => {
        const field=document.activeElement;
        window.legacyCopied=field.value.slice(field.selectionStart,field.selectionEnd);
        return cmd==='copy';
      };
    }""")
    copy.tap()
    expect(feedback).to_contain_text('Campaign backup copied')
    assert page.evaluate("() => window.legacyCopied")==encoded
    page.locator('[data-td-action="selectExport"]').tap()
    expect(field).to_be_focused()
    assert field.evaluate('(f) => f.selectionStart===0 && f.selectionEnd===f.value.length')
    page.locator('[data-td-action="showBackupReview"]').tap()
    paste = page.get_by_label('Paste campaign backup')
    verify = page.locator('[data-td-action="reviewCampaignBackup"]')
    status = page.locator('#td-export-panel [role="status"]')
    def check(text, message):
        paste.fill(text)
        verify.tap()
        expect(status).to_contain_text(message)
    check('', 'Paste a campaign backup first')
    check(encoded[:-3], 'Could not read')
    check(json.dumps({**backup, 'version':2}), 'version is not supported')
    check(json.dumps({**backup, 'account':'excluded'}), 'invalid campaign data')
    check(encoded.replace('"spent":2','"spent":-2'), 'invalid campaign data')
    check(encoded.replace('"xp":340','"xp":{"toString":null}'), 'invalid campaign data')
    check(encoded.replace('"loot":[','"loot":[null,'), 'invalid campaign data')
    check(encoded.replace('"records":{','"records":{"__proto__":{},'), 'invalid campaign data')
    paste.evaluate("(field) => field.value='x'.repeat(32769)")
    verify.tap()
    expect(status).to_contain_text('too large')
    check(json.dumps(backup, sort_keys=True, indent=2), '1 realms cleared · 3 medals · 1 gear items')
    assert page.evaluate('() => ({...localStorage})') == before
    button.tap()
    expect(field).to_have_count(0)
    expect(paste).to_have_count(0)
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
    # A genuinely separate installation receives the text, not storage from this page.
    page = browser.new_page(viewport={"width":390,"height":844},is_mobile=True,has_touch=True)
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.goto(URL)
    page.evaluate("() => localStorage.setItem('test-arcade-balance','123')")
    tower()
    snapshot = page.evaluate('() => ({...localStorage})')
    campaign_key = 'play-earn-td-campaign-v2'
    page.locator('[data-td-action="exportCampaign"]').tap()
    page.locator('[data-td-action="showBackupReview"]').tap()
    paste = page.get_by_label('Paste campaign backup')
    verify = page.locator('[data-td-action="reviewCampaignBackup"]')
    status = page.locator('#td-export-panel [role="status"]')
    prepare = page.locator('[data-td-action="prepareCampaignRestore"]')
    confirm = page.locator('[data-td-action="confirmCampaignRestore"]')
    check(encoded, 'Backup verified')
    paste.fill(encoded.replace('"spent":2','"spent":1'))
    prepare.tap()
    expect(status).to_contain_text('backup changed')
    expect(confirm).to_have_count(0)
    check(encoded, 'Backup verified')
    prepare.tap()
    expect(confirm).to_be_visible()
    assert page.evaluate('() => ({...localStorage})') == snapshot
    page.locator('[data-td-action="cancelCampaignRestore"]').tap()
    expect(paste).to_have_value(encoded)
    prepare.tap()
    # A save that appears after preview must not be overwritten at confirmation.
    page.evaluate("(k) => localStorage.setItem(k,'{unreadable')", campaign_key)
    confirm.tap()
    expect(page.get_by_role('alert')).to_contain_text('will not be overwritten')
    assert page.evaluate("(k) => localStorage.getItem(k)", campaign_key) == '{unreadable'
    page.evaluate("(k) => localStorage.removeItem(k)", campaign_key)
    page.evaluate("""k => {
        window.nativeSetItem = Storage.prototype.setItem;
        Storage.prototype.setItem = function(key, value) {
            if (key === k) throw new DOMException('full','QuotaExceededError');
            return window.nativeSetItem.call(this,key,value);
        };
    }""", campaign_key)
    confirm.tap()
    expect(page.get_by_role('alert')).to_contain_text('Could not save')
    assert page.evaluate('() => ({...localStorage})') == snapshot
    page.evaluate("() => { Storage.prototype.setItem = window.nativeSetItem; }")
    confirm.tap()
    expect(status).to_contain_text('Campaign restored')
    after = page.evaluate('() => ({...localStorage})')
    assert json.loads(after.pop(campaign_key)) == campaign
    assert after == snapshot
    page.reload()
    tower()
    page.locator('[data-td-action="exportCampaign"]').tap()
    assert page.get_by_label('Campaign backup text').input_value() == encoded
    expect(page.locator('[data-td-action="resume"]')).to_have_count(0)
    assert not errors, errors
    browser.close()
    print("Campaign export preserves progression, is selectable and read-only, and excludes battle and arcade data.")
