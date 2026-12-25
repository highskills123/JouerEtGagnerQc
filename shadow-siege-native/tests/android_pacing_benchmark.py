"""Optional recording-free, actual-touch combat pacing check on an isolated emulator.

Run identically against the signed baseline APK and a later signed APK.
Only disposable com.shadow.siege.nativevNNNtest emulator profiles are reset.
"""
import argparse
import json
import re
import statistics
import subprocess
import time
from pathlib import Path

p = argparse.ArgumentParser()
p.add_argument("--package", required=True)
p.add_argument("--out", type=Path, required=True)
args = p.parse_args()
PACKAGE = args.package
assert re.fullmatch(r"com\.shadow\.siege\.nativev\d+test", PACKAGE)
args.out.mkdir(parents=True, exist_ok=True)


def adb(*cmd):
    return subprocess.check_output(["adb", *cmd]).decode(errors="replace")


assert (adb("shell", "getprop", "ro.kernel.qemu").strip() == "1" or
        adb("shell", "getprop", "ro.boot.qemu").strip() == "1"), "isolated emulator only"


def logs():
    return adb("logcat", "-d", "-v", "epoch", "-s", "godot:I", "*:S")


def matches(pattern, content=None):
    found = []
    for line in (logs() if content is None else content).splitlines():
        m = re.search(pattern, line)
        if m:
            try:
                stamp = float(line.split()[0])
            except (ValueError, IndexError):
                continue
            found.append((stamp, m))
    return found


def wait(pattern, count=1, timeout=60):
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        rows = matches(pattern)
        if len(rows) >= count:
            return rows
        time.sleep(0.25)
    raise AssertionError(f"Missing actual emulator marker {pattern} ×{count}")


def tap(name):
    _, m = wait(r"SS_NATIVE_TOUCH " + name + r" (\d+) (\d+)")[-1]
    adb("shell", "input", "tap", *m.groups())


def cast_live():
    for _ in range(3):
        old = len(matches(r"SS_NATIVE_SKILL_TARGETS (\d+)"))
        old_coord = len(matches(r"SS_NATIVE_TOUCH SKILL_BEST (\d+) (\d+)"))
        tap("SKILL")
        _, target = wait(r"SS_NATIVE_SKILL_TARGETS (\d+)", old + 1, 10)[-1]
        if int(target.group(1)) > 0:
            _, coord = wait(r"SS_NATIVE_TOUCH SKILL_BEST (\d+) (\d+)", old_coord + 1, 10)[-1]
            adb("shell", "input", "tap", *coord.groups())
            return
        tap("SKILL")
    raise AssertionError("No live Dragon Slash target")


results = {}
for quality,zoomed in [("cinematic",False), ("balanced",False), ("cinematic",True), ("balanced",True)]:
    sample_name=quality+("_zoom" if zoomed else "")
    adb("shell", "am", "force-stop", PACKAGE)
    assert "Success" in adb("shell", "pm", "clear", PACKAGE)
    prefs = json.dumps({"schema": 1, "hero": "akira", "difficulty": "normal",
                        "visual_quality": quality})
    cmd = f"run-as {PACKAGE} sh -c 'mkdir -p files && cat > files/adventure-preferences-v1.json'"
    subprocess.run(["adb", "shell", cmd], input=prefs.encode(), check=True)
    adb("logcat", "-c")
    try:
        app_started=time.monotonic()
        result = adb("shell", "am", "start", "-W", "-a", "android.intent.action.MAIN",
                     "-c", "android.intent.category.LAUNCHER", "-n",
                     PACKAGE + "/com.godot.game.GodotAppLauncher")
        assert "Status: ok" in result
        wait(r"SS_NATIVE_TOUCH PLAY (\d+) (\d+)")
        menu_ready_seconds=round(time.monotonic()-app_started,3)
        battle_started=time.monotonic()
        tap("PLAY")
        wait("SS_NATIVE_PAINTED_TERRAIN 0 1920 1536")
        wait("SS_NATIVE_PAINTED_HERO akira default 768 768")
        wait(r"SS_NATIVE_TOUCH START (\d+) (\d+)")
        battle_ready_seconds=round(time.monotonic()-battle_started,3)
        if zoomed:
            old_start=len(matches(r"SS_NATIVE_TOUCH START (\d+) (\d+)"))
            tap("BATTLE_ZOOM")
            wait(r"SS_NATIVE_BATTLE_ZOOM 1\.35")
            # V820 focus changes layout. V810 uses the same old START
            # coordinate without recapturing it because its viewport did not resize.
            if int(re.search(r"nativev(\d+)",PACKAGE).group(1))>=820:
                wait(r"SS_NATIVE_TOUCH START (\d+) (\d+)",old_start+1)
                wait(r"SS_NATIVE_COMBAT_VIEWPORT 1\.35 \d+ \d+")
        prep_meminfo=adb("shell","dumpsys","meminfo",PACKAGE)
        prep_pss=re.search(r"TOTAL PSS:\s*([\d,]+)",prep_meminfo)
        tap_started=time.monotonic()
        tap("START")
        began, _ = wait(r"SS_NATIVE_WAVE 1\b")[0]
        tap_to_wave_seen=round(time.monotonic()-tap_started,3)
        # Same actual normal-hit milestone before tapping the very first
        # Dragon Slash. No injected foes, damage, timing or recording.
        second, _ = wait(r"SS_NATIVE_SWORD_IMPACT \d+", count=2, timeout=90)[1]
        cast_live()
        spell, _ = wait(r"SS_NATIVE_PAINTED_SPELL akira 768", timeout=30)[0]
        time.sleep(8)
        content = logs()
        fps = [int(m.group(1)) for _, m in matches(r"SS_NATIVE_RENDER_FPS (\d+)", content)]
        frame_ms = [{"mean": float(m.group(1)), "p95": float(m.group(2)), "n":int(m.group(3))}
                    for _, m in matches(r"SS_NATIVE_RENDER_FRAME_MS ([\d.]+) ([\d.]+) (\d+)", content)]
        def cpu_samples(marker):
            return [{"mean":float(m.group(1)),"p95":float(m.group(2)),"n":int(m.group(3))}
                    for _,m in matches(marker+r" ([\d.]+) ([\d.]+) (\d+)",content)]
        draw_cpu=cpu_samples("SS_NATIVE_RENDER_CPU_MS")
        sim_cpu=cpu_samples("SS_NATIVE_SIM_CPU_MS")
        version=int(re.search(r"nativev(\d+)",PACKAGE).group(1))
        if version>=830:
            assert draw_cpu and sim_cpu and all(row["n"]>0 for row in draw_cpu+sim_cpu)
        stage_cpu={}
        for _,m in matches(r"SS_NATIVE_DRAW_STAGE_MS (terrain|guardians_hero|enemies|effects) ([\d.]+) ([\d.]+) (\d+)",content):
            stage_cpu.setdefault(m.group(1),[]).append({"mean":float(m.group(2)),"p95":float(m.group(3)),"n":int(m.group(4))})
        if version>=850:
            assert set(stage_cpu)=={"terrain","guardians_hero","enemies","effects"}
            assert all(row["n"]>0 for rows in stage_cpu.values() for row in rows)
        static_memory = [int(m.group(1)) for _, m in matches(r"MEMORY_STATIC (\d+)", content)]
        meminfo = adb("shell", "dumpsys", "meminfo", PACKAGE)
        (args.out / f"{sample_name}-meminfo.txt").write_text(meminfo, encoding="utf-8")
        pss = re.search(r"TOTAL PSS:\s*([\d,]+)", meminfo)
        total_pss_kib = int(pss.group(1).replace(",", "")) if pss else None
        launch_metrics=matches(r"SS_NATIVE_WAVE_LAUNCH (\d+) (\d+) ([\d.]+) ([\d.]+) ([\d.]+)",content)
        launch_diag=None
        if launch_metrics:
            m=launch_metrics[0][1]
            launch_diag={"remaining_frames":int(m.group(2)),"warmup_ms":float(m.group(3)),"command_ms":float(m.group(4)),"simulation_elapsed":float(m.group(5))}
        sim_hits=[float(m.group(2)) for _,m in matches(r"SS_NATIVE_SWORD_SIM_TIME (\d+) ([\d.]+)",content)]
        spell_sim=[float(m.group(1)) for _,m in matches(r"SS_NATIVE_SPELL_SIM_TIME akira ([\d.]+)",content)]
        results[sample_name] = {
            "tap_start_to_wave_marker_seen_seconds":tap_to_wave_seen,
            "tap_measurement_includes_harness_polling": True,
            "wave_launch_diagnostic":launch_diag,
            "actual_sword_impact_sim_times":sim_hits,
            "actual_spell_draw_sim_times":spell_sim,
            "quality": quality, "zoomed": zoomed,
            "launch_to_menu_ready_seconds":menu_ready_seconds,
            "tap_play_to_battle_ready_seconds":battle_ready_seconds,
            "android_total_pss_kib_preparation":int(prep_pss.group(1).replace(",","")) if prep_pss else None,
            "wave_to_second_normal_impact_seconds": round(second-began,3),
            "wave_to_first_dragon_slash_draw_seconds": round(spell-began,3),
            "fps_samples": fps,
            "fps_estimated_frame_period_ms": round(1000/statistics.median(fps),2) if fps and statistics.median(fps)>0 else None,
            "measured_frame_intervals_ms": frame_ms,
            "render_submission_cpu_ms":draw_cpu,
            "simulation_and_hud_cpu_ms":sim_cpu,
            "render_stage_cpu_ms":stage_cpu,
            "godot_static_memory_bytes_samples": static_memory,
            "android_total_pss_kib_after_same_combat_sample": total_pss_kib,
            "recording": False,
        }
        print(sample_name, results[sample_name], flush=True)
    finally:
        (args.out / f"{sample_name}-logcat.txt").write_text(logs(), encoding="utf-8")
(args.out / "pacing.json").write_text(json.dumps({"package":PACKAGE,"results":results,
    "platform":"Android emulator; not a physical handset"}, indent=2), encoding="utf-8")
