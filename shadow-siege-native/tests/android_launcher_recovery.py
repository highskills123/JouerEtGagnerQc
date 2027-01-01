"""Narrow Android emulator infrastructure recovery, never a game recovery.

Only dismiss the exact Pixel Launcher system ANR overlay. Do not dismiss
Shadow Siege ANRs, arbitrary dialogs or app crashes, and preserve evidence.
"""
import re
import subprocess
import xml.etree.ElementTree as ET
from pathlib import Path

def close_position(xml):
    try:
        nodes=list(ET.fromstring(xml).iter("node"))
    except ET.ParseError:
        return None
    title=any(n.get("package")=="android" and n.get("text")=="Pixel Launcher isn't responding" for n in nodes)
    if not title:return None
    buttons=[n for n in nodes if n.get("package")=="android" and n.get("text")=="Close app" and n.get("resource-id")=="android:id/aerr_close"]
    if len(buttons)!=1:return None
    coords=re.fullmatch(r"\[(\d+),(\d+)\]\[(\d+),(\d+)\]",buttons[0].get("bounds",""))
    if not coords:return None
    x1,y1,x2,y2=map(int,coords.groups())
    return ((x1+x2)//2,(y1+y2)//2) if x1<x2 and y1<y2 else None

def dismiss_pixel_launcher_anr(out):
    """Attempt one exact overlay recovery; return False on any uncertainty."""
    try:
        prop=subprocess.check_output(["adb","shell","getprop","ro.kernel.qemu"],timeout=8).strip()
        if prop!=b"1":return False
        path="/data/local/tmp/shadow-siege-ci-window.xml"
        subprocess.run(["adb","shell","uiautomator","dump",path],check=True,timeout=20,stdout=subprocess.DEVNULL)
        raw=subprocess.check_output(["adb","shell","cat",path],timeout=8)
        pos=close_position(raw)
        if pos is None:return False
        out=Path(out)
        (out/"pixel-launcher-anr.xml").write_bytes(raw)
        (out/"pixel-launcher-anr.png").write_bytes(subprocess.check_output(["adb","exec-out","screencap","-p"],timeout=8))
        subprocess.run(["adb","shell","input","tap",str(pos[0]),str(pos[1])],check=True,timeout=8)
        print("Recovered exact Pixel Launcher ANR overlay on isolated Android emulator; continuing real game test.")
        return True
    except (subprocess.SubprocessError,OSError):
        return False
