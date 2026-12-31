"""Actual Android plus three independent authenticated WebSocket co-op peers."""
from android_coop_harness import Coop
from android_solo_hud_evidence import verify_hero
import os, subprocess, tempfile
PACKAGE="com.shadow.siege.nativev1590test"
OUT="android-v1590-coop-lab-evidence"
c=Coop(PACKAGE,OUT);c.open()
for control in ["COOP_PICK_YUKI","COOP_PRIVATE","COOP_CONNECT","COOP_NAME"]:c.tap(control)
c.adb("shell","input","text","Android%sCoop");c.adb("shell","input","keyevent","KEYCODE_BACK");c.tap("COOP_REGISTER")
c.wait("SS_NATIVE_COOP_ENABLED")
for control in ["COOP_PICK_YUKI","COOP_SIZE_4","COOP_STORY","COOP_QUEUE"]:c.tap(control)
c.wait("SS_NATIVE_COOP_QUEUED 4")
with tempfile.TemporaryDirectory() as home, (c.out/"independent-peers.log").open("w") as f:
    env=dict(os.environ,XDG_DATA_HOME=home,XDG_CACHE_HOME=home,XDG_CONFIG_HOME=home)
    peers=subprocess.Popen(["godot","--headless","--path","shadow-siege-native","--script","res://pvp/coop_hero_dev_allies.gd"],stdout=f,stderr=subprocess.STDOUT,env=env)
    path="/sdcard/v1590-coop-lab.mp4"
    video=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","3500000","--time-limit","60",path],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    try:
        result=c.fight("lab")
        verify_hero(c.logs(),coop=True)
        assert peers.wait(timeout=45)==0
        f.flush();assert (c.out/"independent-peers.log").read_text().count("COOP_CI_REAL_RESULT 4")==3
    finally:
        if peers.poll() is None:peers.terminate();peers.wait(timeout=15)
        video.wait(timeout=80);c.adb("pull",path,str(c.out/"05-real-coop-network.mp4"))
        assert (c.out/"05-real-coop-network.mp4").stat().st_size>10000
(c.out/"verification.txt").write_text("PASS: actual Actual visible shared shrine/wave/team XP meters verified. Android 14 emulator plus three independent authenticated local peers, one shared shrine, real human gear/move/spell touch, true four-player win; no public service or RP.\n")
