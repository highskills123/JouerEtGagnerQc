"""Chromium smoke: serve assets/web on port 8765 before running."""
import os
from pathlib import Path

from playwright.sync_api import sync_playwright

with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=os.getenv("CHROMIUM_PATH", "/usr/bin/chromium"))
    page = browser.new_page(viewport={"width": 390, "height": 844}, device_scale_factor=1)
    errors = []
    page.on("pageerror", lambda error: errors.append(str(error)))
    page.add_init_script("""window.spriteCalls = [];
        const original = CanvasRenderingContext2D.prototype.drawImage;
        CanvasRenderingContext2D.prototype.drawImage = function(image, ...args) {
            if (image.src?.endsWith('/td-enemy-atlas.svg') && window.spriteCalls.length < 2000) {
                window.spriteCalls.push(args.slice(0, 4));
            }
            return original.call(this, image, ...args);
        };""")
    page.goto(os.getenv("SHADOW_SIEGE_URL", "http://127.0.0.1:8765/"))
    page.locator('nav [data-nav="games"]').click()
    page.locator('[data-game="tower"]').click()
    page.locator('[data-td-map="0"]').click()
    page.locator('[data-td-cell="11"]').click()
    assert page.locator('#td-gold').inner_text() == '175'
    page.locator('[data-td-action="wave"]').click()
    for _ in range(80):
        calls = page.evaluate("() => window.spriteCalls")
        if len({row[0] for row in calls}) >= 3:
            break
        page.wait_for_timeout(50)
    else:
        raise AssertionError(f"Sprite atlas did not cycle through frames: {calls[:6]}")
    assert all(0 <= x <= 320 and 0 <= y <= 640 and x % 64 == y % 64 == 0 and w == h == 64
               for x, y, w, h in calls)
    page.locator('[data-td-action="pause"]').click()
    assert page.locator('#td-paused').is_visible()
    assert not errors, errors
    if os.getenv("SHADOW_SIEGE_SCREENSHOT"):
        page.locator('#td-canvas').screenshot(path=Path(os.environ["SHADOW_SIEGE_SCREENSHOT"]))
    print("Mobile Chromium: wave, sprite atlas playback and pause passed.")
    browser.close()
