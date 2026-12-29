"""Actual Android private squad UI against independent local WebSocket fixture clients."""
from pathlib import Path
import subprocess,time,re,atexit,os,tempfile
PACKAGE="com.shadow.siege.nativev1180test"
OUT=Path("android-v1180-party-pvp-evidence");OUT.mkdir(exist_ok=True)
def adb(*args):return subprocess.check_output(["adb",*args])
def logs():return adb("logcat","-d","-v","brief").decode(errors="replace")
def wait(pattern,timeout=90,anchor=None,count=1):
    end=time.monotonic()+timeout
    while time.monotonic()<end:
        log=logs()
        if anchor:
            anchors=list(re.finditer(anchor,log))
            log=log[anchors[-1].end():] if anchors else ""
        m=list(re.finditer(pattern,log))
        if len(m)>=count:return m[-1]
        time.sleep(.2)
    raise AssertionError("Missing real Android team evidence: "+pattern)
def tap(name,anchor=None,count=1):
    m=wait(r"SS_NATIVE_TOUCH "+name+r" (\d+) (\d+)",anchor=anchor,count=count)
    adb("shell","input","tap",*m.groups())
def shot(name):(OUT/(name+".png")).write_bytes(adb("exec-out","screencap","-p"))
@atexit.register
def preserve():
    try:shot("99-final-screen");(OUT/"logcat.txt").write_text(logs())
    except Exception as e:print("Diagnostic:",repr(e))
assert adb("shell","getprop","ro.kernel.qemu").strip()==b"1" or adb("shell","getprop","ro.boot.qemu").strip()==b"1"
adb("shell","am","force-stop",PACKAGE);assert b"Success" in adb("shell","pm","clear",PACKAGE)
adb("logcat","-c")
assert b"Status: ok" in adb("shell","am","start","-W","-a","android.intent.action.MAIN","-c","android.intent.category.LAUNCHER","-n",PACKAGE+"/com.godot.game.GodotAppLauncher")
tap("MODES");tap("RANKED_PVP");tap("PVP_CONNECT");tap("PVP_NAME")
adb("shell","input","text","Android%sTeam")
before=len(re.findall(r"SS_NATIVE_TOUCH PVP_REGISTER (\d+) (\d+)",logs()))
adb("shell","input","keyevent","KEYCODE_ENTER");tap("PVP_REGISTER",count=before+1)
wait("SS_NATIVE_PVP_PROFILE 1000 BRONZE")

tap("PVP_TEAM");wait("SS_NATIVE_TEAM_READY");tap("PVP_SQUAD");wait("SS_NATIVE_PARTY_VIEW 0 0 0 0 0")
for size in (2,4):
    with tempfile.TemporaryDirectory() as datadir, (OUT/f"opponents-{size}.log").open("w") as f:
        env=os.environ|{key:datadir for key in ("XDG_DATA_HOME","XDG_CONFIG_HOME","XDG_CACHE_HOME")}
        proc=subprocess.Popen(["godot","--headless","--path","shadow-siege-native","--script","res://pvp/dev_party_opponents.gd","--",str(size)],stdout=f,stderr=subprocess.STDOUT,env=env)
        try:
            end=time.monotonic()+30;invite=None
            while time.monotonic()<end:
                invite=re.search(rf"PARTY_CI_INVITE {size} ([0-9A-F]{{12}})",(OUT/f"opponents-{size}.log").read_text())
                if invite:break
                assert proc.poll() is None;time.sleep(.2)
            assert invite
            # True touch entry into the independent leader's private invite code.
            empty="SS_NATIVE_PARTY_VIEW 0 0 0 0 0"
            tap("PVP_PARTY_CODE",empty)
            adb("shell","input","text",invite.group(1))
            adb("shell","input","keyevent","KEYCODE_BACK");time.sleep(.5)
            tap("PVP_PARTY_JOIN",empty)
            full=rf"SS_NATIVE_PARTY_VIEW {size} {size} 0 0 0"
            wait(full,timeout=35)
            shot(f"01-{size}v{size}-joined-squad")
            start=rf"SS_NATIVE_TEAM_MATCH {size} (\d+)"
            m=wait(start,timeout=45);seat=int(m.group(1));assert 0<=seat<size
            wait("SS_NATIVE_PVP_RESOURCE_HUD 4",anchor=start)
            for x,y in [(1,3),(4,2),(4,4),(5,3),(5,4)]:
                tap("PVP_ROSTER_SPIRIT",start);tap(f"PVP_PAD_{x}_{y}",start)
                wait(f"SS_NATIVE_PVP_PLACED {x} {y} spirit",anchor=start,timeout=20)
            tap("PVP_READY",start)
            wait("SS_NATIVE_PVP_PROJECTILE spirit",anchor=start,timeout=90)
            shot(f"02-{size}v{size}-actual-squad-combat")
            result_pattern=rf"SS_NATIVE_PARTY_RESULT {size} (\d+) (\d+) 16 SOLO 1000"
            result=wait(result_pattern,timeout=330,anchor=start)
            assert int(result.group(1))==0 and int(result.group(2))==seat
            wait(rf"SS_NATIVE_PARTY_VIEW {size} {size} 0 0 1",anchor=start)
            wait("SS_NATIVE_TEAM_VICTORY_ART 1536 512",anchor=start)
            shot(f"03-{size}v{size}-retained-victorious-squad")
            tap("PVP_TEAM_COPY_RESULT",start)
            wait("SS_NATIVE_TEAM_RESULT_COPIED",anchor=start)
            tap("PVP_PARTY_LEAVE",result_pattern)
            wait(empty,anchor=result_pattern)
            shot(f"04-{size}v{size}-left-squad")
            assert proc.wait(timeout=20)==0
            assert (OUT/f"opponents-{size}.log").read_text().count(f"PARTY_CI_REAL_RESULT {size} ")==size*2-1
        finally:
            if proc.poll() is None:proc.terminate();proc.wait(timeout=15)
(OUT/"verification.txt").write_text("PASS: actual installed Android joins independent private 2- and 4-member squads by touch and invite code, enters full-party matchmaking, fights using lawful placements and server projectiles, wins both with +16 separate team RP, returns to same squad with visible genuine victory artwork and manual anonymous result copy, then leaves. Local emulator and independent scripted test clients only; no public service.\n")
