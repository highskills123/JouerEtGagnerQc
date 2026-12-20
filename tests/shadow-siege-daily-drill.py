"""Mobile: a local-midnight rotation is separate from practice and campaign saves."""
import os
from datetime import datetime, timezone

from playwright.sync_api import expect, sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    page = browser.new_page(viewport={"width": 390, "height": 844}, is_mobile=True, has_touch=True,
                            timezone_id="America/Toronto")
    old = datetime(2026, 12, 20, 4, 59, tzinfo=timezone.utc)
    new = datetime(2026, 12, 20, 5, 1, tzinfo=timezone.utc)
    page.clock.set_fixed_time(old)
    errors = []
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))

    def tower():
        for selector in ('nav [data-nav="games"]', '[data-game="tower"]'):
            page.locator(selector).tap()

    def win():
        page.evaluate("Object.assign(game.td,{phase:'won',wave:3})")
        expect(page.locator('.td-result')).to_contain_text('Daily drill')
        expect(page.locator('.td-training-best')).to_contain_text('100%')
        expect(page.locator('.td-result [data-action="finish"]')).to_have_count(0)

    tower()
    play = page.locator('.td-daily-panel [data-td-action="dailyPractice"]')
    first_day = int(play.get_attribute('data-td-day'))
    first_choice = page.locator('.td-daily-panel p').first.inner_text()
    play.tap()
    assert page.evaluate("game.td.fixedKit && game.td.dailyDay===%d" % first_day)
    win()
    page.reload()
    tower()
    expect(page.locator('.td-daily-best')).to_contain_text('Today’s best: 100%')
    expect(page.locator('.td-practice-panel .td-training-best')).to_have_text(
        'No clear recorded on this difficulty.'
    )
    page.clock.set_fixed_time(new)
    play.tap()
    assert not page.evaluate("Boolean(game.td)")
    expect(play).to_have_attribute('data-td-day', str(first_day + 1))
    expect(page.locator('.td-daily-best')).to_have_text('No clear today.')
    assert page.locator('.td-daily-panel p').first.inner_text() != first_choice
    play.tap()
    assert page.evaluate("game.td.fixedKit && game.td.dailyDay===%d" % (first_day + 1))
    win()
    for key in ('play-earn-td-save-v1', 'play-earn-td-campaign-v2',
                'play-earn-td-training-records-v1', 'play-earn-td-fixed-training-records-v1'):
        assert page.evaluate("key=>localStorage.getItem(key)", key) is None
    assert not errors, errors
    browser.close()
    print("Daily drill changes at Toronto midnight and records only its own score.")
