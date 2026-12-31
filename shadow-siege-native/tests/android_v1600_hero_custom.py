"""Actual installed native Hero Defense: real hero selection, gear, moves, spell and five waves."""
from pathlib import Path
from android_solo_hud_evidence import verify_hero
import atexit,json,re,subprocess,time
PACKAGE="com.shadow.siege.nativev1600test"
OUT=Path("android-v1600-hero-custom-evidence");OUT.mkdir(exist_ok=True)
def adb(*args):return subprocess.check_output(["adb",*args])
assert adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or adb("shell","getprop","ro.boot.qemu").strip()==b"1"
def logs():return adb("logcat","-d","-v","brief").decode(errors="replace")
def wait(pattern,timeout=180):
    deadline=time.monotonic()+timeout
    while time.monotonic()<deadline:
        m=list(re.finditer(pattern,logs()))
        if m:return m[-1]
        time.sleep(.22)
    raise AssertionError("Missing actual Hero Defense Android evidence "+pattern)
def tap(name):
    m=wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)")
    adb("shell","input","tap",*m.groups());time.sleep(.25)
def shot(name):(OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))
@atexit.register
def diag():
    try:(OUT/"final-logcat.txt").write_text(logs());shot("99-final-screen")
    except Exception as err:print(err)
adb("shell","am","force-stop",PACKAGE);assert b"Success" in adb("shell","pm","clear",PACKAGE)
adb("logcat","-c");assert b"Status: ok" in adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",PACKAGE+"/com.godot.game.GodotAppLauncher")
tap("MODES");tap("CUSTOM_GAMES");tap("CUSTOM_HERO_DEFENSE")
tap("HERO_SELECT_YUKI");wait("SS_NATIVE_HERO_DEFENSE_SELECT yuki false")
tap("HERO_HEROIC");wait("SS_NATIVE_HERO_DEFENSE_SELECT yuki true")
tap("HERO_STORY");wait("SS_NATIVE_HERO_DEFENSE_SELECT yuki false")
tap("HERO_PLAY");wait("SS_NATIVE_HERO_DEFENSE_START yuki false 14 9")
tap("HERO_GEAR_EDGE");wait("SS_NATIVE_HERO_DEFENSE_EQUIP edge 1 135")
tap("HERO_GEAR_FOCUS");wait("SS_NATIVE_HERO_DEFENSE_EQUIP focus 1 40")
shot("01-actual-yuki-gear-preparation")
wait("SS_NATIVE_HERO_DEFENSE_PHASE build 0 ")
path="/sdcard/v1600-hero-defense.mp4"
video=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","3500000","--time-limit","60",path],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
move_processed=0;spell_processed=0;spell_seen=0;saw_move=False;saw_spell=False
def gear_if_available(wave):
    for kind in ["edge","focus","stride"]:
        # Only actual availability reports since the current preparation.
        text=logs();matches=list(re.finditer(fr"SS_NATIVE_HERO_DEFENSE_PHASE build {wave} [0-9]+",text))
        if not matches:continue
        equips=list(re.finditer(r"SS_NATIVE_HERO_DEFENSE_EQUIP ",text))
        start=max(matches[-1].end(),equips[-1].end() if equips else 0)
        time.sleep(.45);now=logs()
        if re.search(fr"SS_NATIVE_HERO_GEAR_AVAILABLE {kind} [0-9]+ [0-9]+",now[start:]):
            before=len(re.findall(r"SS_NATIVE_HERO_DEFENSE_EQUIP "+kind+r" ",now))
            tap("HERO_GEAR_"+kind.upper())
            deadline=time.monotonic()+5
            while time.monotonic()<deadline:
                if len(re.findall(r"SS_NATIVE_HERO_DEFENSE_EQUIP "+kind+r" ",logs()))>before:break
                time.sleep(.2)
try:
    for wave in range(1,6):
        tap("HERO_WAVE");wait(fr"SS_NATIVE_HERO_DEFENSE_PHASE wave {wave} ")
        aim=False;deadline=time.monotonic()+240
        while time.monotonic()<deadline:
            text=logs()
            if "SS_NATIVE_HERO_DEFENSE_RESULT " in text or re.search(fr"SS_NATIVE_HERO_DEFENSE_PHASE build {wave} ",text):break
            cast_count=len(re.findall("SS_NATIVE_HERO_DEFENSE_SPELL yuki ",text))
            if cast_count>spell_seen:
                spell_seen=cast_count;aim=False
                if not saw_spell:shot("03-actual-yuki-spell");saw_spell=True
            move_matches=list(re.finditer(r"SS_NATIVE_TOUCH HERO_MOVE_TARGET (\d+) (\d+)",text))
            skill_matches=list(re.finditer(r"SS_NATIVE_TOUCH HERO_SPELL_TARGET (\d+) (\d+)",text))
            if len(skill_matches)>spell_processed:
                if not aim:tap("HERO_SPELL");aim=True
                adb("shell","input","tap",*skill_matches[-1].groups());spell_processed=len(skill_matches);time.sleep(.15)
            elif not aim and len(move_matches)>move_processed:
                adb("shell","input","tap",*move_matches[-1].groups());move_processed=len(move_matches);time.sleep(.15)
                if not saw_move and "SS_NATIVE_HERO_DEFENSE_MOVE " in logs():shot("02-actual-hero-move");saw_move=True
            else:time.sleep(.15)
        else:raise AssertionError("Hero Defense actual wave did not end")
        if wave<5:gear_if_available(wave)
    end=wait(r"SS_NATIVE_HERO_DEFENSE_RESULT (\{[^\n]+\})")
    r=json.loads(end.group(1));assert r["hero"]=="yuki" and r["phase"]=="won" and r["level"]>1 and r["spells"]>0 and r["recorded"]
    wait("SS_NATIVE_CUSTOM_HERO_DRAW yuki attack ");wait("SS_NATIVE_CUSTOM_HERO_SPELL_DRAW yuki ")
    wait(r"SS_NATIVE_HERO_HUD_VALUES won \d+ \d+ 5 \d+ \d+ \d+ 1000 \d+")
    wait(r"SS_NATIVE_HERO_HUD_ART res://assets/hud-gold.svg res://assets/hud-shrine.svg res://assets/hud-wave.svg res://assets/actions/upgrade.svg")
    verify_hero(logs())
    shot("04-actual-hero-defense-victory")
    assert saw_move and saw_spell
    record=json.loads(adb("shell","run-as",PACKAGE,"cat","files/custom-games-records-v1.json"))
    assert record["records"]["hero:story:yuki"]["plays"]==1 and record["records"]["hero:story:yuki"]["best_level"]==r["level"]
finally:
    video.wait(timeout=80);adb("pull",path,str(OUT/"05-real-hero-defense-combat.mp4"))
    assert (OUT/"05-real-hero-defense-combat.mp4").stat().st_size>10000
(OUT/"verification.txt").write_text("PASS: actual installed Yuki selection, Story/Heroic selection, legally paid temporary gear, native hero movement and skill touches with original attack/spell visual, five actual hero-only waves and personal record. Actual native resource and earned-XP meters and original HUD art verified. Android 14 emulator only.\n")
