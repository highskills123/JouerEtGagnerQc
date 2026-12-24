"""Black-box tests against the already-built debug APK on an isolated Android AVD.

ADB touches the actual native WebView through Android accessibility bounds.
There are no injected JavaScript calls, synthetic visibility events, or player data.
"""
from pathlib import Path
import os
import re
import subprocess
import time
import xml.etree.ElementTree as ET

ADB = os.environ.get("ADB", "adb")
PACKAGE = os.environ.get("SHADOW_ANDROID_PACKAGE", "com.joueretgagner.jouer_et_gagner.ssv110test")
OUT = Path(os.environ.get("SHADOW_ANDROID_REPORT", "android-smoke"))
OUT.mkdir(parents=True, exist_ok=True)


def adb(*args, timeout=30):
    return subprocess.check_output([ADB, *args], timeout=timeout, stderr=subprocess.STDOUT).decode(errors="replace").strip()


def dump():
    # Delete stale XML: uiautomator can report success without producing a new dump.
    adb("shell", "rm", "-f", "/sdcard/shadow-ui.xml")
    adb("shell", "uiautomator", "dump", "/sdcard/shadow-ui.xml", timeout=25)
    raw = adb("shell", "cat", "/sdcard/shadow-ui.xml")
    (OUT/"last-ui.xml").write_text(raw)
    return ET.fromstring(raw[raw.index("<"):]).iter("node")


def labels(node):
    return [" ".join(s.split()) for s in (node.get("text", ""), node.get("content-desc", "")) if s.strip()]


def bounds(node):
    x1, y1, x2, y2 = map(int, re.findall(r"\d+", node.get("bounds", "[0,0][0,0]")))
    return x1, y1, x2, y2


def find(pattern, *, scroll=None, tries=10, clickable=False, allow_offscreen=False):
    rx = re.compile(pattern, re.I)
    seen = []
    for _ in range(tries):
        try:
            nodes = list(dump())
            seen = [s for node in nodes for s in labels(node)]
        except (subprocess.SubprocessError, ValueError, ET.ParseError) as exc:
            print("Waiting for UI:", str(exc)[:160], flush=True)
            time.sleep(1)
            continue
        matches = []
        clipped = None
        for node in nodes:
            if not any(rx.search(s) for s in labels(node)):
                continue
            x1,y1,x2,y2 = bounds(node)
            if not allow_offscreen and (x2-x1<5 or y2-y1<5 or node.get("visible-to-user") == "false"):
                continue
            if clickable and (node.get("enabled")=="false"):
                continue
            # WebView can report off-screen DOM bounds clipped at the device edge,
            # even when the fixed app navigation overlays that coordinate.
            # Scroll ordinary content fully above the navigation before touching.
            nav = any(s.casefold() in {"home","arcade","earn","wallet","profile"} for s in labels(node))
            if clickable and not nav and (y1<60 or y2>1260):
                clipped = "up" if y1<60 else "down"
                continue
            # Prefer buttons/interactive nodes over duplicate static text.
            score = (node.get("clickable")=="true" or node.get("class","").endswith("Button"), (x2-x1)*(y2-y1))
            matches.append((score, node))
        if matches:
            chosen = max(matches, key=lambda entry:entry[0])[1]
            print("Found:", labels(chosen), bounds(chosen), flush=True)
            return chosen
        if scroll or clipped:
            # Avoid the bottom navigation and status bars.
            y1,y2 = (1100, 430) if (clipped or scroll)=="down" else (430, 1100)
            adb("shell", "input", "swipe", "360", str(y1), "360", str(y2), "450")
        time.sleep(.4)
    raise AssertionError(f"Did not find {pattern!r}. Last visible labels: {seen}")


def tap(pattern, *, scroll=None, tries=10):
    node = find(pattern, scroll=scroll, tries=tries, clickable=True)
    x1,y1,x2,y2 = bounds(node)
    adb("shell", "input", "tap", str((x1+x2)//2), str((y1+y2)//2))


def ensure_home_training_expanded():
    labels_seen=[label for node in dump() for label in labels(node)]
    if any(label == "Hide earlier tactical drills" for label in labels_seen):
        return
    tap(r"^Show [0-9]+ more tactical drills$", scroll="down", tries=18)


def enter_arcade_challenge(pattern):
    # The Arcade exposes every boss shortcut directly in a much shorter scroll
    # area. Tap the actual native navigation rather than chasing offscreen hub
    # cards in a long WebView accessibility dump.
    tap(r"^Arcade$", tries=6)
    tap(pattern, scroll="down", tries=18)


def tap_from_arcade_top(pattern):
    # Returning to Arcade restores the card/scroll position of the previous
    # challenge. Guide/Open Shadow Siege is above it, near the first spotlight.
    # Start by looking upward, then allow a downward scan if already at top.
    try:
        tap(pattern, scroll="up", tries=14)
    except AssertionError:
        tap(pattern, scroll="down", tries=10)


def open_guardian_codex():
    # Maps can preserve a very different scroll offset after a trial. Return to
    # the real Arcade first, where the direct guide is adjacent to the feature.
    tap(r"^Arcade$", tries=6)
    direct = r"^Compare [0-9]+ guardians$"
    if any(re.search(direct, label, re.I) for node in dump() for label in labels(node)):
        tap_from_arcade_top(direct)
        find(r"^Close guardian codex$", scroll="down", tries=10)
        return
    # Older signed APKs have only a hub shortcut. Opening from Arcade resets
    # the hub to its top, so search downward (not upward from the wrong offset).
    tap_from_arcade_top(r"^Open Shadow Siege")
    tap(r"^Guardian guide [0-9]+ guardians$", scroll="down", tries=12)
    tap(r"^Open guardian codex$", scroll="down", tries=8)


def foreground():
    activity = adb("shell", "cmd", "package", "resolve-activity", "--brief", PACKAGE).splitlines()[-1]
    assert activity.startswith(PACKAGE+"/"), activity
    adb("shell", "am", "start", "-W", "-n", activity)


def capture():
    try:
        (OUT/"last-screen.png").write_bytes(subprocess.check_output([ADB,"exec-out","screencap","-p"],timeout=15))
    except subprocess.SubprocessError:
        pass
    try:
        (OUT/"logcat.txt").write_text(adb("logcat","-d","-t","1000",timeout=15))
    except subprocess.SubprocessError:
        pass


def main():
    # A fresh emulator, not a real player's installation.
    adb("shell", "wm", "size", "720x1440")
    adb("shell", "wm", "density", "320")
    adb("shell", "input", "keyevent", "KEYCODE_WAKEUP")
    adb("shell", "wm", "dismiss-keyguard")
    adb("shell", "cmd", "connectivity", "airplane-mode", "enable")
    adb("shell", "svc", "wifi", "disable")
    adb("shell", "svc", "data", "disable")
    assert adb("shell", "settings", "get", "global", "airplane_mode_on")=="1"
    foreground()
    find(r"^Ready to play\?$", tries=20)
    tap(r"^Open Shadow Siege", scroll="down")
    find(r"^ECLIPSE$", scroll="up")
    if os.environ.get("SHADOW_ANDROID_FROSTSPIRE")=="1":
        enter_arcade_challenge(r"^Play frostspire challenge$")
        find(r"^Frostspire Citadel$", scroll="up")
        find(r"^1940$", allow_offscreen=True)
        find(r"^Rift Hammer, level 1 at 2, 6", allow_offscreen=True)
        find(r"^Prism Scribe, level 1 at 4, 6", allow_offscreen=True)
        find(r"^Glacier Ronin, level 1 at 4, 4", allow_offscreen=True)
        tap(r"^Maps$", scroll="up")
        print("Verified installed Frostspire Court entry with Glacier Ronin and two shield breakers.",flush=True)
    if os.environ.get("SHADOW_ANDROID_ARCHIVE")=="1":
        enter_arcade_challenge(r"^Play archive challenge$")
        find(r"^Celestial Archive$", scroll="up")
        find(r"^1825$", allow_offscreen=True)
        find(r"^Runic Quill, level 1 at 4, 3", allow_offscreen=True)
        find(r"^Frost Mage, level 1 at 2, 4", allow_offscreen=True)
        find(r"^Spirit Archer, level 1 at 4, 2", allow_offscreen=True)
        tap(r"^Maps$", scroll="up")
        print("Verified installed Archive Court entry with Ren and three original guardians.",flush=True)
    if os.environ.get("SHADOW_ANDROID_CLOCKWORK")=="1":
        enter_arcade_challenge(r"^Play clockwork challenge$")
        find(r"^Clockwork Bastion$", scroll="up")
        find(r"^1680$", allow_offscreen=True)
        find(r"^Harmony Harp, level 1 at 4, 3", allow_offscreen=True)
        find(r"^Frost Mage, level 1 at 2, 4", allow_offscreen=True)
        find(r"^Rift Hammer, level 1 at 2, 2", allow_offscreen=True)
        tap(r"^Maps$", scroll="up")
        print("Verified installed Clockwork Court entry with three different guardians in position.",flush=True)
    if os.environ.get("SHADOW_ANDROID_ASTRAL")=="1":
        enter_arcade_challenge(r"^Play astral challenge$")
        find(r"^Aurora Observatory$", scroll="up")
        find(r"^1600$", allow_offscreen=True)
        find(r"^Tide Keeper, level 1 at 4, 3", allow_offscreen=True)
        find(r"^Spirit Archer, level 1 at 1, 3", allow_offscreen=True)
        tap(r"^Maps$", scroll="up")
        print("Verified installed Astral Court entry, original realm and fixed guardians.",flush=True)
    if os.environ.get("SHADOW_ANDROID_MIST")=="1":
        enter_arcade_challenge(r"^Play mist challenge$")
        find(r"^Eclipse Throne$", scroll="up")
        find(r"^1570$", allow_offscreen=True)
        find(r"^Tide Keeper, level 1 at 1, 5", allow_offscreen=True)
        find(r"^Frost Mage, level 1 at 3, 6", allow_offscreen=True)
        tap(r"^Maps$", scroll="up")
        print("Verified installed Mist Court entry with Tide Keeper and Frost Mage.",flush=True)
    if os.environ.get("SHADOW_ANDROID_JADE")=="1":
        enter_arcade_challenge(r"^Play jade challenge$")
        find(r"^Jade Labyrinth$", scroll="up")
        find(r"^1470$", allow_offscreen=True)
        find(r"^Sun Herald, level 1 at 4, 5", allow_offscreen=True)
        find(r"^Prism Scribe, level 1 at 4, 4", allow_offscreen=True)
        tap(r"^Maps$", scroll="up")
        print("Verified installed Sovereign Court entry with Sun Herald and Prism Scribe.",flush=True)
    if os.environ.get("SHADOW_ANDROID_STORM")=="1":
        enter_arcade_challenge(r"^Play storm challenge$")
        find(r"^Scarlet Skyline$", scroll="up")
        find(r"^1325$")
        tap(r"^Maps$", scroll="up")
        print("Verified installed Storm Throne entry with fixed kit.",flush=True)
    enter_arcade_challenge(r"^Play boss challenge$")
    find(r"^Crystal Abyss$", scroll="up")
    find(r"^0/3$")
    find(r"^1065$")
    tap(r"^Maps$", scroll="up")
    if os.environ.get("SHADOW_ANDROID_GUARDIAN_CODEX")=="1":
        open_guardian_codex()
        tap(r"^Control$", scroll="down")
        find(r"^Rift Hammer$", scroll="down", allow_offscreen=True)
        if os.environ.get("SHADOW_ANDROID_SEAL_MONK")=="1":
            tap(r"^Support$", scroll="up")
            find(r"^Seal Monk$", scroll="down", allow_offscreen=True)
            print("Verified installed Seal Monk in the support guardian codex.",flush=True)
        tap(r"^Close guardian codex$", scroll="up")
        find(r"^Sora(?:$| Wind Dancer)", scroll="down", allow_offscreen=True)
        print("Verified installed Guardian codex with Rift Hammer and fourth hero Sora.",flush=True)
    # If leaving the trial is confirmed, perform only that explicit in-app step.
    tap(r"^Campaign (?:Twelve|[1-9][0-9]*) realms$", scroll="up" if os.environ.get("SHADOW_ANDROID_GUARDIAN_CODEX")=="1" else "down", tries=16)
    tap(r"Sakura Gate", scroll="down", tries=8)
    find(r"^Sakura Gate$", scroll="up")
    if os.environ.get("SHADOW_ANDROID_SCOUT")=="1":
        tap(r"^Scout next wave$", scroll="down")
        find(r"^Suggested guardians$", allow_offscreen=True)
        tap(r"^Blade Guardian.*Low-cost damage", scroll="down")
        find(r"^Preview only|^Scout suggestion", allow_offscreen=True)
        find(r"^245$", allow_offscreen=True)
        tap(r"^Build tile at 2, 2(?: ·|$)", scroll="up")
        find(r"^245$", allow_offscreen=True)
        tap(r"^Deploy · 70 gold$", scroll="down")
        print("Verified installed scout recommendation and a free preview followed by explicit purchase.",flush=True)
    else:
        tap(r"^Build tile at 2, 2(?: ·|$)", scroll="down")
    find(r"^Blade Guardian, level 1 at 2, 2", scroll="up")
    # Resolve the launch button first, then use one shell command for start +
    # Home so runner scheduling cannot consume the entire opening wave.
    node = find(r"^Start wave 1$", scroll="up", clickable=True)
    x1,y1,x2,y2 = bounds(node)
    adb("shell", f"input tap {(x1+x2)//2} {(y1+y2)//2}; sleep 0.35; input keyevent KEYCODE_HOME")
    # Verify the application really left the foreground rather than relying on
    # an input event alone. Do not accept a completed wave as a pause success.
    for _ in range(8):
        activity = adb("shell", "dumpsys", "activity", "activities")
        resumed = [line for line in activity.splitlines() if ("topResumedActivity" in line or "mResumedActivity" in line)]
        if resumed and all(PACKAGE not in line for line in resumed):
            print("Verified native Home left the application foreground.",flush=True)
            break
        time.sleep(.25)
    else:
        raise AssertionError("Android Home did not leave the game foreground")
    time.sleep(2)
    foreground()
    find(r"^Paused while you were away\.$", scroll="up")
    tap(r"^Resume wave$", scroll="up")
    # Interrupt the run. The checkpoint should be the formation before wave 1,
    # not the transient training or partially played wave.
    adb("shell", "am", "force-stop", PACKAGE)
    foreground()
    find(r"^Ready to play\?$", tries=15)
    find(r"Saved battle available", scroll="down")
    tap(r"^Open Shadow Siege", scroll="up")
    tap(r"^Resume Sakura Gate · Wave 1$", scroll="down")
    find(r"^Checkpoint restored\. Prepare for wave 1\.$", allow_offscreen=True)
    find(r"^Blade Guardian, level 1 at 2, 2", allow_offscreen=True)
    find(r"^175$", allow_offscreen=True)
    find(r"^Start wave 1$", allow_offscreen=True)
    # Return to Home, scroll in content, and touch the bottom navigation.
    tap(r"^Home$", tries=4)
    adb("shell", "input", "swipe", "360", "1100", "360", "430", "450")
    tap(r"^Arcade$", tries=4)
    find(r"^6 of 6 games$", scroll="down")
    if os.environ.get("SHADOW_ANDROID_MIST")=="1":
        tap(r"^Profile$", tries=4)
        find(r"^Shadow Siege progress$", scroll="down")
        find(r"^Sakura Gate · Wave 1$", allow_offscreen=True)
        tap(r"^Resume saved battle$", scroll="down")
        find(r"^Blade Guardian, level 1 at 2, 2", allow_offscreen=True)
        find(r"^175$", allow_offscreen=True)
        print("Verified installed local progress profile and profile checkpoint shortcut.",flush=True)
    if os.environ.get("SHADOW_ANDROID_ACHIEVEMENTS")=="1":
        tap(r"^Profile$", tries=4)
        tap(r"^View$", scroll="down")
        find(r"^Shrine Defender$", allow_offscreen=True)
        find(r"^Boss Challenger$", allow_offscreen=True)
        find(r"^Arcade achievements$", allow_offscreen=True)
        tap(r"^Home$", tries=4)
        tap(r"^Play daily drill$", scroll="down")
        find(r"Daily drill · No permanent rewards", allow_offscreen=True)
        tap(r"^Profile$", tries=4)
        find(r"^Sakura Gate · Wave 1$", allow_offscreen=True)
        print("Verified installed campaign achievements and Home daily drill with checkpoint preserved.",flush=True)
    if os.environ.get("SHADOW_ANDROID_NEXT_STORY")=="1":
        tap(r"^Home$", tries=4)
        tap(r"^Play next Story mission$", scroll="down")
        find(r"^Start a new battle\?$", scroll="up")
        tap(r"^Keep current save$", scroll="down")
        tap(r"^Resume Sakura Gate · Wave 1$", scroll="down")
        find(r"^Blade Guardian, level 1 at 2, 2", allow_offscreen=True)
        find(r"^175$", allow_offscreen=True)
        print("Verified installed next Story shortcut and explicit keep-save confirmation.",flush=True)
    if os.environ.get("SHADOW_ANDROID_RIME_FORGE")=="1":
        tap(r"^Home$", tries=4)
        ensure_home_training_expanded()
        tap(r"^Play Rime Forge training$", scroll="down")
        find(r"^2200$", allow_offscreen=True)
        find(r"0/6 burning Rime Shells hit", allow_offscreen=True)
        tap(r"^Home$", tries=4)
        tap(r"^Resume saved battle", scroll="down")
        find(r"^Blade Guardian, level 1 at 2, 2", allow_offscreen=True)
        find(r"^175$", allow_offscreen=True)
        print("Verified installed Rime Forge direct entry and unchanged campaign formation.",flush=True)
    if os.environ.get("SHADOW_ANDROID_EMBERGLASS")=="1":
        tap(r"^Home$", tries=4)
        if any(re.search(r"Show \d+ more boss trials", " ".join(labels(node))) for node in dump()):
            tap(r"^Show \d+ more boss trials$", scroll="down")
        tap(r"^Play emberglass challenge$", scroll="down")
        find(r"^2050$", allow_offscreen=True)
        find(r"rime breaths interrupted", allow_offscreen=True)
        tap(r"^Home$", tries=4)
        tap(r"^Resume saved battle", scroll="down")
        find(r"^Blade Guardian, level 1 at 2, 2", allow_offscreen=True)
        find(r"^175$", allow_offscreen=True)
        print("Verified installed Emberglass Court direct entry and unchanged campaign formation.",flush=True)
    if os.environ.get("SHADOW_ANDROID_LAST_STAND")=="1":
        tap(r"^Home$", tries=4)
        ensure_home_training_expanded()
        tap(r"^Play Last Stand training$", scroll="down")
        find(r"^1800$", allow_offscreen=True)
        find(r"0/4 Bastion Rams hit in the final stretch", allow_offscreen=True)
        tap(r"^Home$", tries=4)
        tap(r"^Resume saved battle", scroll="down")
        find(r"^Blade Guardian, level 1 at 2, 2", allow_offscreen=True)
        find(r"^175$", allow_offscreen=True)
        print("Verified installed Last Stand direct entry and unchanged campaign formation.",flush=True)
    if os.environ.get("SHADOW_ANDROID_SOLAR")=="1":
        tap(r"^Home$", tries=4)
        tap(r"^Play solar challenge$", scroll="down")
        find(r"^2235$", allow_offscreen=True)
        find(r"solar surges interrupted", allow_offscreen=True)
        tap(r"^Home$", tries=4)
        tap(r"^Resume saved battle", scroll="down")
        find(r"^Blade Guardian, level 1 at 2, 2", allow_offscreen=True)
        find(r"^175$", allow_offscreen=True)
        print("Verified installed Solar Court direct entry and unchanged campaign formation.",flush=True)
    if os.environ.get("SHADOW_ANDROID_LOTUS_RELAY")=="1":
        tap(r"^Home$", tries=4)
        ensure_home_training_expanded()
        tap(r"^Play Lotus Relay training$", scroll="down")
        find(r"^1600$", allow_offscreen=True)
        find(r"0/4 guardian attacks accelerated", allow_offscreen=True)
        tap(r"^Home$", tries=4)
        tap(r"^Resume saved battle", scroll="down")
        find(r"^Blade Guardian, level 1 at 2, 2", allow_offscreen=True)
        find(r"^175$", allow_offscreen=True)
        print("Verified installed Lotus Relay and unchanged campaign formation.",flush=True)
    if os.environ.get("SHADOW_ANDROID_RIPTIDE_RUN")=="1":
        tap(r"^Home$", tries=4)
        tap(r"^Play Riptide Run training$", scroll="down")
        find(r"^1850$", allow_offscreen=True)
        find(r"0/2 movement cooldowns refreshed", allow_offscreen=True)
        tap(r"^Home$", tries=4)
        tap(r"^Resume saved battle", scroll="down")
        find(r"^Blade Guardian, level 1 at 2, 2", allow_offscreen=True)
        find(r"^175$", allow_offscreen=True)
        print("Verified installed Riptide Run and unchanged campaign formation.",flush=True)
    if os.environ.get("SHADOW_ANDROID_BEACON_NETWORK")=="1":
        tap(r"^Home$", tries=4)
        tap(r"^Play Beacon Network training$", scroll="down")
        find(r"^1900$", allow_offscreen=True)
        find(r"0/4 extended-range hits", allow_offscreen=True)
        tap(r"^Home$", tries=4)
        tap(r"^Resume saved battle", scroll="down")
        find(r"^Blade Guardian, level 1 at 2, 2", allow_offscreen=True)
        find(r"^175$", allow_offscreen=True)
        print("Verified installed Beacon Network and unchanged campaign formation.",flush=True)
    if os.environ.get("SHADOW_ANDROID_OPAL_ETCHING")=="1":
        tap(r"^Home$", tries=4)
        tap(r"^Play Opal Etching training$", scroll="down")
        find(r"^1950$", allow_offscreen=True)
        find(r"0/2 Opal Wards etched", allow_offscreen=True)
        tap(r"^Home$", tries=4)
        tap(r"^Resume saved battle", scroll="down")
        find(r"^Blade Guardian, level 1 at 2, 2", allow_offscreen=True)
        find(r"^175$", allow_offscreen=True)
        print("Verified installed Opal Etching and unchanged campaign formation.",flush=True)
    if os.environ.get("SHADOW_ANDROID_OPAL_VANGUARD")=="1":
        tap(r"^Home$", tries=4)
        tap(r"^Play Opal Vanguard training$", scroll="down")
        find(r"^2200$", allow_offscreen=True)
        find(r"0/6 distinct marked foes hit", allow_offscreen=True)
        tap(r"^Home$", tries=4)
        tap(r"^Resume saved battle", scroll="down")
        find(r"^Blade Guardian, level 1 at 2, 2", allow_offscreen=True)
        find(r"^175$", allow_offscreen=True)
        print("Verified installed Opal Vanguard and unchanged campaign formation.",flush=True)
    if os.environ.get("SHADOW_ANDROID_SPHINX_TRIAL")=="1":
        tap(r"^Home$", tries=4)
        tap(r"^Play opal challenge$", scroll="down")
        find(r"^2675$", allow_offscreen=True)
        find(r"0/1 Opal Sphinx defeated", allow_offscreen=True)
        tap(r"^Home$", tries=4)
        tap(r"^Resume saved battle", scroll="down")
        find(r"^Blade Guardian, level 1 at 2, 2", allow_offscreen=True)
        find(r"^175$", allow_offscreen=True)
        print("Verified installed Opal Court and unchanged campaign formation.",flush=True)
    if os.environ.get("SHADOW_ANDROID_OATH_WATCH")=="1":
        tap(r"^Home$", tries=4)
        ensure_home_training_expanded()
        tap(r"^Play Oath Watch training$", scroll="down")
        find(r"^2500$", allow_offscreen=True)
        find(r"0/4 charging boss hits", allow_offscreen=True)
        tap(r"^Home$", tries=4)
        tap(r"^Resume saved battle", scroll="down")
        find(r"^Blade Guardian, level 1 at 2, 2", allow_offscreen=True)
        find(r"^175$", allow_offscreen=True)
        print("Verified installed Oath Watch and unchanged campaign formation.",flush=True)
    if os.environ.get("SHADOW_ANDROID_REEF_TRIAL")=="1":
        tap(r"^Home$", tries=4)
        tap(r"^Play pearl challenge$", scroll="down")
        find(r"^2520$", allow_offscreen=True)
        find(r"0 choruses interrupted", allow_offscreen=True)
        tap(r"^Home$", tries=4)
        tap(r"^Resume saved battle", scroll="down")
        find(r"^Blade Guardian, level 1 at 2, 2", allow_offscreen=True)
        find(r"^175$", allow_offscreen=True)
        print("Verified installed Pearl Court and unchanged campaign formation.",flush=True)
    if os.environ.get("SHADOW_ANDROID_UNDERTOW_RELAY")=="1":
        tap(r"^Home$", tries=4)
        ensure_home_training_expanded()
        tap(r"^Play Undertow Relay training$", scroll="down")
        find(r"^1850$", allow_offscreen=True)
        find(r"0.0/6.0s protected move recovery", allow_offscreen=True)
        tap(r"^Home$", tries=4)
        tap(r"^Resume saved battle", scroll="down")
        find(r"^Blade Guardian, level 1 at 2, 2", allow_offscreen=True)
        find(r"^175$", allow_offscreen=True)
        print("Verified installed Undertow Relay direct entry and unchanged campaign formation.",flush=True)
    if os.environ.get("SHADOW_ANDROID_ABYSS_TRIAL")=="1":
        tap(r"^Home$", tries=4)
        tap(r"^Play abyssal challenge$", scroll="down")
        find(r"^2725$", allow_offscreen=True)
        find(r"0 grasps evaded", allow_offscreen=True)
        tap(r"^Home$", tries=4)
        tap(r"^Resume saved battle", scroll="down")
        find(r"^Blade Guardian, level 1 at 2, 2", allow_offscreen=True)
        find(r"^175$", allow_offscreen=True)
        print("Verified installed Abyssal Court direct entry and unchanged campaign formation.",flush=True)
    if os.environ.get("SHADOW_ANDROID_BRIAR_TRIAL")=="1":
        tap(r"^Home$", tries=4)
        tap(r"^Play briar challenge$", scroll="down")
        find(r"^2445$", allow_offscreen=True)
        find(r"0 crowns interrupted", allow_offscreen=True)
        tap(r"^Home$", tries=4)
        tap(r"^Resume saved battle", scroll="down")
        find(r"^Blade Guardian, level 1 at 2, 2", allow_offscreen=True)
        find(r"^175$", allow_offscreen=True)
        print("Verified installed Briar Crown Court direct entry and unchanged campaign formation.",flush=True)
    if os.environ.get("SHADOW_ANDROID_BRIAR_GROVE")=="1":
        tap(r"^Home$", tries=4)
        ensure_home_training_expanded()
        tap(r"^Play Briar Grove training$", scroll="down")
        find(r"^1750$", allow_offscreen=True)
        find(r"0/4 Herald gifts suppressed", allow_offscreen=True)
        tap(r"^Home$", tries=4)
        tap(r"^Resume saved battle", scroll="down")
        find(r"^Blade Guardian, level 1 at 2, 2", allow_offscreen=True)
        find(r"^175$", allow_offscreen=True)
        print("Verified installed Briar Grove direct entry and unchanged campaign formation.",flush=True)
    if os.environ.get("SHADOW_ANDROID_LUNAR")=="1":
        tap(r"^Home$", tries=4)
        tap(r"^Play lunar challenge$", scroll="down")
        find(r"^2320$", allow_offscreen=True)
        find(r"lunar shrouds interrupted", allow_offscreen=True)
        tap(r"^Home$", tries=4)
        tap(r"^Resume saved battle", scroll="down")
        find(r"^Blade Guardian, level 1 at 2, 2", allow_offscreen=True)
        find(r"^175$", allow_offscreen=True)
        print("Verified installed Lunarglass Court direct entry and unchanged campaign formation.",flush=True)
    if os.environ.get("SHADOW_ANDROID_TWILIGHT_FORGE")=="1":
        tap(r"^Home$", tries=4)
        ensure_home_training_expanded()
        tap(r"^Play Twilight Forge training$", scroll="down")
        find(r"^1700$", allow_offscreen=True)
        find(r"0/6 dual-status foes hit", allow_offscreen=True)
        tap(r"^Home$", tries=4)
        tap(r"^Resume saved battle", scroll="down")
        find(r"^Blade Guardian, level 1 at 2, 2", allow_offscreen=True)
        find(r"^175$", allow_offscreen=True)
        print("Verified installed Twilight Forge direct entry and unchanged campaign formation.",flush=True)
    if os.environ.get("SHADOW_ANDROID_PRISMFORGE")=="1":
        tap(r"^Home$", tries=4)
        tap(r"^Play prismforge challenge$", scroll="down")
        find(r"^2190$", allow_offscreen=True)
        find(r"linked rituals interrupted", allow_offscreen=True)
        tap(r"^Home$", tries=4)
        tap(r"^Resume saved battle", scroll="down")
        find(r"^Blade Guardian, level 1 at 2, 2", allow_offscreen=True)
        find(r"^175$", allow_offscreen=True)
        print("Verified installed Prismforge Court direct entry and unchanged campaign formation.",flush=True)
    print("PASS: installed APK, offline launch, featured game, Mirror Court, real background pause/resume, restored campaign formation, sticky Arcade navigation", flush=True)


if __name__ == "__main__":
    try:
        main()
    finally:
        capture()
