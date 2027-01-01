"""Optional real-browser smoke test: start the local server on port 8765."""
import os,re
from playwright.sync_api import sync_playwright
with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.environ.get("CHROMIUM_PATH","/usr/bin/chromium"),args=['--no-sandbox'])
    page=browser.new_page(viewport={"width":390,"height":844},device_scale_factor=1)
    errors=[]
    page.on("pageerror",lambda err: errors.append(str(err)))
    page.goto("http://127.0.0.1:8765/")
    page.screenshot(path="/tmp/PlayAndEarn_V6_home.png",full_page=True)
    page.locator('button[data-action="games"]').click()
    page.locator('button[data-action="daily"]').click()
    assert page.get_by_text("50 arcade coins added!",exact=True).is_visible()
    assert page.locator('[data-game]').count()==7
    page.locator('[data-game="tower"]').click()
    page.get_by_role('button',name=re.compile('Sakura Gate')).click()
    assert page.locator('#td-canvas').is_visible()
    page.locator('[data-td-cell="11"]').click()
    assert page.locator('#td-gold').inner_text() == '175'
    page.locator('[data-td-action="wave"]').click()
    page.locator('[data-td-action="pause"]').click()
    assert page.locator('#td-paused').is_visible()
    page.locator('[data-nav="games"]').first.click()
    page.locator('[data-game="math"]').click()
    for _ in range(5):
        a,b=map(int,re.findall(r'\d+',page.locator('.question').inner_text()))
        answer=a*b if '×' in page.locator('.question').inner_text() else a+b
        page.locator(f'[data-answer="{answer}"]').click()
    page.locator('[data-action="finish"]').click()
    page.locator('nav [data-nav="missions"]').click()
    page.screenshot(path="/tmp/PlayAndEarn_V6_offers.png",full_page=True)
    for key in ['survey-demo','app-demo','game-demo','research-demo','trial-demo']:
        page.locator('nav [data-nav="missions"]').click()
        page.locator(f'[data-action="offer:{key}"]').click()
        page.locator(f'[data-action="start-offer:{key}"]').click()
        if key in ['survey-demo','research-demo']:
            page.locator('select[name="preference"]').select_option('Puzzle')
            page.locator('select[name="duration"]').select_option('Under 5 minutes')
        else: page.locator('input[name="confirm"]').check()
        page.locator('#demo-offer-form button').click()
    page.locator('nav [data-nav="wallet"]').click()
    assert '$0.00' in page.locator('.amount').inner_text()
    assert '$8.20' in page.locator('.card.listrow').filter(has_text='Pending offer rewards').inner_text()
    page.locator('nav [data-nav="tracking"]').click()
    page.screenshot(path="/tmp/PlayAndEarn_V6_progress.png",full_page=True)
    page.locator('nav [data-nav="profile"]').click()
    page.locator('[data-action="admin"]').click()
    for key in ['survey-demo','app-demo','game-demo','research-demo','trial-demo']:
        page.locator(f'[data-action="demo-approve:{key}"]').click()
    page.locator('nav [data-nav="wallet"]').click()
    assert '$8.20' in page.locator('.amount').inner_text()
    page.locator('[data-action="withdraw"]').click()
    page.locator('#withdraw-form button').click()
    assert '$3.20' in page.locator('.amount').inner_text()
    page.locator('nav [data-nav="profile"]').click()
    page.locator('[data-action="admin"]').click()
    page.locator('button[value="rejected"]').click()
    page.locator('nav [data-nav="wallet"]').click()
    assert '$8.20' in page.locator('.amount').inner_text()
    assert page.evaluate('document.documentElement.scrollWidth<=innerWidth')
    page.screenshot(path=os.environ.get("JG_SCREENSHOT","/tmp/play-earn-us.png"),full_page=True)
    assert not errors,errors
    browser.close()
