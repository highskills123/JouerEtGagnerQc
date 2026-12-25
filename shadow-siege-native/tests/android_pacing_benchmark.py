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
for quality in ["cinematic", "balanced"]:
    adb("shell", "am", "force-stop", PACKAGE)
    assert "Success" in adb("shell", "pm", "clear", PACKAGE)
    prefs = json.dumps({"schema": 1, "hero": "akira", "difficulty": "normal",
                        "visual_quality": quality})
    cmd = f"run-as {PACKAGE} sh -c 'mkdir -p files && cat > files/adventure-preferences-v1.json'"
    subprocess.run(["adb", "shell", cmd], input=prefs.encode(), check=True)
    adb("logcat", "-c")
    try:
        result = adb("shell", "am", "start", "-W", "-a", "android.intent.action.MAIN",
                     "-c", "android.intent.category.LAUNCHER", "-n",
                     PACKAGE + "/com.godot.game.GodotAppLauncher")
        assert "Status: ok" in result
        tap("PLAY")
        wait("SS_NATIVE_PAINTED_TERRAIN 0 1920 1536")
        wait("SS_NATIVE_PAINTED_HERO akira default 768 768")
        tap("START")
        began, _ = wait(r"SS_NATIVE_WAVE 1\b")[0]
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
        static_memory = [int(m.group(1)) for _, m in matches(r"MEMORY_STATIC (\d+)", content)]
        meminfo = adb("shell", "dumpsys", "meminfo", PACKAGE)
        (args.out / f"{quality}-meminfo.txt").write_text(meminfo, encoding="utf-8")
        pss = re.search(r"TOTAL PSS:\s*([\d,]+)", meminfo)
        total_pss_kib = int(pss.group(1).replace(",", "")) if pss else None
        results[quality] = {
            "wave_to_second_normal_impact_seconds": round(second-began,3),
            "wave_to_first_dragon_slash_draw_seconds": round(spell-began,3),
            "fps_samples": fps,
            "fps_estimated_frame_period_ms": round(1000/statistics.median(fps),2) if fps and statistics.median(fps)>0 else None,
            "measured_frame_intervals_ms": frame_ms,
            "godot_static_memory_bytes_samples": static_memory,
            "android_total_pss_kib_after_same_combat_sample": total_pss_kib,
            "recording": False,
        }
        print(quality, results[quality], flush=True)
    finally:
        (args.out / f"{quality}-logcat.txt").write_text(logs(), encoding="utf-8")
(args.out / "pacing.json").write_text(json.dumps({"package":PACKAGE,"results":results,
    "platform":"Android emulator; not a physical handset"}, indent=2), encoding="utf-8")
