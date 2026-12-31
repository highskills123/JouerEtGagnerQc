"""Narrow recovery for an Android emulator's known Pixel Launcher ANR.
Do not hide, dismiss or retry any game crash/ANR or an unknown modal.
The caller still must see the actual next native application marker.
"""
import re
import subprocess
import time
import xml.etree.ElementTree as ET

TITLE = "Pixel Launcher isn't responding"

def launcher_close_target(xml):
    try:
        root = ET.fromstring(xml)
    except (ET.ParseError, TypeError):
        return None
    nodes = list(root.iter("node"))
    titles = [n for n in nodes if n.get("package") == "android" and n.get("text") == TITLE]
    if len(titles) != 1:
        return None
    # Never treat a separate application or an unrelated alert as Launcher.
    buttons = [n for n in nodes if n.get("package") == "android" and n.get("text") == "Close app" and n.get("enabled") == "true"]
    if len(buttons) != 1:
        return None
    pattern = r"^\[(\d+),(\d+)\]\[(\d+),(\d+)\]$"
    match = re.fullmatch(pattern, buttons[0].get("bounds", ""))
    if not match:
        return None
    x1, y1, x2, y2 = map(int, match.groups())
    if not (0 <= x1 < x2 <= 10000 and 0 <= y1 < y2 <= 10000):
        return None
    return (str((x1+x2)//2), str((y1+y2)//2))

def dismiss_pixel_launcher_only():
    path = "/sdcard/ss-ci-launcher-anr.xml"
    try:
        # Never inspect or interact with a physical device, even if a future
        # caller forgets its own emulator-only assertion.
        first = subprocess.check_output(["adb","shell","getprop","ro.kernel.qemu"],timeout=3).strip()
        second = b"1" if first == b"1" else subprocess.check_output(["adb","shell","getprop","ro.boot.qemu"],timeout=3).strip()
        if first != b"1" and second != b"1":
            return False
        # A failed dump must never read a stale XML from an earlier dialog.
        subprocess.run(["adb","shell","rm","-f",path],timeout=3,check=True,stdout=subprocess.DEVNULL)
        subprocess.run(["adb","shell","uiautomator","dump",path],timeout=8,check=True,stdout=subprocess.DEVNULL)
        raw = subprocess.check_output(["adb","shell","cat",path],timeout=3)
        pos = launcher_close_target(raw)
        if pos is None:
            return False
        subprocess.run(["adb","shell","input","tap",*pos],check=True,timeout=5)
        print("ANDROID_LAUNCHER_GUARD: dismissed verified Pixel Launcher system-only ANR; native marker remains required",flush=True)
        return True
    except (subprocess.SubprocessError, OSError):
        return False


def tap_then_native_marker(tap,wait,name,pattern):
    """Retry only a lost tap behind the exact system Launcher dialog.
    Always require the real native marker, with no generic alert dismissal.
    """
    tap(name)
    try:
        return wait(pattern,timeout=12)
    except AssertionError:
        if dismiss_pixel_launcher_only():
            time.sleep(.5)
            tap(name)
        return wait(pattern)
