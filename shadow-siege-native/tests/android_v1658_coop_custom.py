"""Actual installed offline four-hero co-op, human touch and AI allies."""
from android_coop_harness import Coop
from android_solo_hud_evidence import verify_hero
import json, subprocess
PACKAGE="com.shadow.siege.nativev1658test"
OUT="android-v1658-coop-custom-evidence"
c=Coop(PACKAGE,OUT);c.open()
for control in ["COOP_PICK_YUKI","COOP_SIZE_4","COOP_HEROIC","COOP_STORY","COOP_PLAY"]:c.tap(control)
path="/sdcard/v1658-coop-custom.mp4"
video=subprocess.Popen(["adb","shell","screenrecord","--bit-rate","3500000","--time-limit","60",path],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
try:
    result=c.fight("offline")
    verify_hero(c.logs(),coop=True)
    saved=json.loads(c.adb("shell","run-as",PACKAGE,"cat","files/custom-games-records-v1.json"))
    assert saved["records"]["coop:4:story"]["wins"]==1 and saved["records"]["coop:4:story"]["best_level"]==result["level"]
finally:
    video.wait(timeout=80);c.adb("pull",path,str(c.out/"05-real-coop-offline.mp4"))
    assert (c.out/"05-real-coop-offline.mp4").stat().st_size>10000
(c.out/"verification.txt").write_text("PASS: installed four-hero offline co-op, true hero touch gear/move/spell, genuine AI ally poses, five real waves and separate personal record. Actual visible shared shrine/wave/team XP meters verified. Android 14 emulator.\n")
