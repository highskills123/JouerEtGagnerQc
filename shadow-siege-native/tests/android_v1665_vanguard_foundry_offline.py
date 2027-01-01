from android_vanguard_harness import run
PACKAGE="com.shadow.siege.nativev1665test"
run(PACKAGE,"android-v1665-vanguard-foundry-offline-evidence","offline",1,"SS_NATIVE_VANGUARD_ART res://assets/vanguard-obsidian-foundry-painted.webp 1215 1539",verify_art=True,verify_full_map_builder=True,variant="obsidian-foundry",new_layout=True,verify_tactics=True,verify_guide=True,verify_forecast=True,verify_warrior_stats=False,verify_debrief=True)
