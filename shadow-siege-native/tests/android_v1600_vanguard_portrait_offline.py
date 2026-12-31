from android_vanguard_harness import run
PACKAGE="com.shadow.siege.nativev1600test"
run(PACKAGE,"android-v1600-vanguard-portrait-offline-evidence","offline",1,"SS_NATIVE_VANGUARD_ART res://assets/vanguard-emerald-stair-painted.webp 1170 1530",verify_art=True,variant="emerald-stair",new_layout=True,verify_tactics=True,verify_guide=True,verify_forecast=True,verify_debrief=True)
