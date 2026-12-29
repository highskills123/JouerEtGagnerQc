"""Actual touch login: stable form, verified emulator-only launcher recovery."""
import re
import time
import xml.etree.ElementTree as ET

def launcher_close_target(xml_bytes):
    """Only accept the exact Android Pixel Launcher ANR system dialog.

    A game ANR, arbitrary dialog or malformed XML never authorizes a tap.
    """
    try:
        root=ET.fromstring(xml_bytes)
    except (ET.ParseError, TypeError):
        return None
    nodes=list(root.iter("node"))
    if not any(n.get("package")=="android" and n.get("text")=="Pixel Launcher isn't responding" for n in nodes):
        return None
    for n in nodes:
        if n.get("package")!="android" or n.get("text")!="Close app" or n.get("enabled")!="true":
            continue
        bounds=re.fullmatch(r"\[(\d+),(\d+)\]\[(\d+),(\d+)\]",n.get("bounds",""))
        if not bounds:continue
        x0,y0,x1,y1=map(int,bounds.groups())
        if x1>x0 and y1>y0:return str((x0+x1)//2),str((y0+y1)//2)
    return None

def recover_launcher_anr(adb):
    if not (adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or adb("shell","getprop","ro.boot.qemu").strip()==b"1"):
        return False
    target="/sdcard/shadow-siege-ci-window.xml"
    try:
        adb("shell","uiautomator","dump",target)
        xml=adb("shell","cat",target)
        pos=launcher_close_target(xml)
        if pos is None:return False
        adb("shell","input","tap",*pos)
        print("ANDROID_EMULATOR_PIXEL_LAUNCHER_ANR_CLOSED",flush=True)
        time.sleep(1)
        return True
    except Exception as exc:
        print("Launcher recovery diagnostic:",type(exc).__name__,flush=True)
        return False

def login(adb, wait, tap, name):
    tap("MODES")
    # A background Pixel Launcher ANR once covered the otherwise functioning
    # game's native home on CI. Only recover that exact OS dialog, once, on
    # a confirmed disposable emulator. Still require the actual game marker.
    try:
        wait(r"SS_NATIVE_TOUCH RANKED_PVP (\d+) (\d+)",timeout=20)
    except AssertionError:
        if not recover_launcher_anr(adb):raise
        tap("MODES")
        wait(r"SS_NATIVE_TOUCH RANKED_PVP (\d+) (\d+)",timeout=60)
    tap("RANKED_PVP")
    tap("PVP_NAME")
    adb("shell", "input", "text", name.replace(" ", "%s"))
    adb("shell", "input", "keyevent", "KEYCODE_ENTER")
    info = wait(r"SS_NATIVE_PVP_LOGIN_FORM disconnected " + str(len(name)) + r" (\d+) (\d+)")
    adb("shell", "input", "tap", *info.groups())
    ready = wait(r"SS_NATIVE_PVP_LOGIN_FORM connected " + str(len(name)) + r" (\d+) (\d+)")
    adb("shell", "input", "tap", *ready.groups())
    wait("SS_NATIVE_PVP_PROFILE 1000 BRONZE")
