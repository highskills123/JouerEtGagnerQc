"""Real touch smoke for the installed standalone debug-signed Android APK."""
from pathlib import Path
import subprocess
import re
import time

PACKAGE = "com.shadow.siege.nativev443test"
OUT = Path("android-native-evidence")
OUT.mkdir(exist_ok=True)

def adb(*args):
    return subprocess.check_output(["adb", *args])

def logs():
    return adb("logcat", "-d", "-v", "brief").decode(errors="replace")

def wait_for(pattern, timeout=60):
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        matches = list(re.finditer(pattern, logs()))
        if matches:
            return matches[-1]
        time.sleep(1)
    raise AssertionError(f"Missing Android application evidence: {pattern}")

def tap(name):
    m = wait_for(r"SS_NATIVE_TOUCH " + name + r" (\d+) (\d+)")
    x, y = m.groups()
    adb("shell", "input", "tap", x, y)

def shot(name):
    (OUT / (name + ".png")).write_bytes(adb("exec-out", "screencap", "-p"))

try:
    adb("shell", "wm", "size", "720x1280")
    adb("shell", "wm", "density", "240")
    adb("shell", "svc", "wifi", "disable")
    adb("shell", "svc", "data", "disable")
    adb("logcat", "-c")
    adb("shell", "monkey", "-p", PACKAGE, "1")
    wait_for(r"SS_NATIVE_TOUCH PLAY (\d+) (\d+)")
    shot("01-menu")
    tap("PLAY")
    wait_for(r"SS_NATIVE_TOUCH PLACE (\d+) (\d+)")
    tap("PLACE")
    wait_for(r"SS_NATIVE_PLACED 1 1")
    shot("02-placement")
    tap("START")
    wait_for(r"SS_NATIVE_WAVE 1")
    shot("03-wave")
    adb("shell", "input", "keyevent", "KEYCODE_HOME")
    wait_for("SS_NATIVE_BACKGROUND_PAUSED")
    adb("shell", "monkey", "-p", PACKAGE, "1")
    time.sleep(3)
    shot("04-explicit-resume")
    assert adb("shell", "pidof", PACKAGE).strip()
    assert "SS_NATIVE_RESUMED" not in logs()
    tap("PAUSE")
    wait_for("SS_NATIVE_RESUMED")
    shot("05-resumed")
    (OUT / "verification.txt").write_text("PASS: offline menu, native touch placement, wave start, background pause and return. Android emulator, not physical phone.\n")
finally:
    (OUT / "logcat.txt").write_text(logs())
