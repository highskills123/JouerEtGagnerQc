"""Resolve the exact disposable Android test identity before any emulator step."""
from dataclasses import dataclass
from pathlib import Path
import argparse
import ast
import re
import subprocess

ROOT = Path(__file__).resolve().parents[1]

# These original imported arena dimensions are independently verified by
# ranked_moonbridge_art/clockwork_art/thunderforge_practice source tests.
# Do not let an APK identity migration silently mutate visual assertions.
ARENA_EVIDENCE = {
    "maze_catacombs": ("SS_NATIVE_MAZE_ART res://assets/verdant-catacombs-painted.webp 855 1536", "SS_NATIVE_MAZE_CATACOMBS_PILLARS_DRAW res://assets/catacombs-barricade-painted.webp 512 512 21"),
    "grand_economy_room": ("SS_NATIVE_SHARED_MATCH 4 0 27 27 0", "SS_NATIVE_GRAND_ECONOMY_ART res://assets/grand-ember-exchange-painted.webp 1536 1536 8"),
    "fusion_custom": ("SS_NATIVE_FUSION_ART res://assets/runeforge-fusion-painted.webp 1536 961 33",),
    "spire_custom": ("SS_NATIVE_FUSION_ART res://assets/astral-spire-painted.webp 961 1536 41",),
    "moonbridge_pvp": ("SS_NATIVE_MOONBRIDGE_ART 1402 1122", "SS_NATIVE_PVP_ARENA_DRAW moonbridge-ranked-v1 1402 1122 35"),
    "mixed_pvp": ("SS_NATIVE_PVP_ARENA_DRAW moonbridge-ranked-v1 1402 1122 35",),
    "forge_pvp": ("SS_NATIVE_THUNDERFORGE_ART 1402 1122", "SS_NATIVE_PVP_ARENA_DRAW thunderforge-ranked-v1 1402 1122 36"),
    "clockwork_pvp": ("SS_NATIVE_CLOCKWORK_ART 1402 1122", "SS_NATIVE_PVP_ARENA_DRAW clockwork-ranked-v1 1402 1122 44"),
    "team_mixed_pvp": ("SS_NATIVE_PVP_ARENA_DRAW clockwork-ranked-v1 1402 1122 44",),
    "online_watch_pvp": ("SS_NATIVE_PVP_ARENA_DRAW clockwork-ranked-v1 1402 1122 44",),
}

@dataclass(frozen=True)
class Identity:
    version: int
    package: str
    apk: str
    version_name: str

def current_identity(root=ROOT):
    preset = (root / "export_presets.cfg").read_text()
    versions = re.findall(r"^version/code=(\d+)$", preset, re.M)
    packages = re.findall(r'^package/unique_name="([^"]+)"$', preset, re.M)
    names = re.findall(r'^version/name="([^"]+)"$', preset, re.M)
    if len(versions) != 1 or len(packages) != 1 or len(names) != 1:
        raise ValueError("Expected one exact test export preset")
    version = int(versions[0])
    package = f"com.shadow.siege.nativev{version}test"
    if packages[0] != package:
        raise ValueError(f"Export version/package mismatch: {version} / {packages[0]}")
    version_name = f"{version//1000}.{version//100%10}.{version%100:02d}-native-test"
    if names[0] != version_name:
        raise ValueError(f"Display version mismatch: {names[0]} / {version_name}")
    return Identity(version, package, f"ShadowSiege-Native-V{version}-Test.apk",version_name)

def literal_package(path):
    for node in ast.parse(path.read_text(), filename=str(path)).body:
        if isinstance(node, ast.Assign) and any(
            isinstance(target, ast.Name) and target.id == "PACKAGE" for target in node.targets
        ):
            return ast.literal_eval(node.value)
    raise ValueError(f"No literal PACKAGE in {path.name}")

def verify(root=ROOT):
    identity = current_identity(root)
    workflow = (root.parent / ".github/workflows/shadow-siege-native-android.yml").read_text()
    version = identity.version
    if f"name: Shadow Siege native Android V{version}" not in workflow or identity.apk not in workflow:
        raise ValueError("Workflow and export preset differ")
    if f"package: name='{identity.package}' versionCode='{version}' versionName='{identity.version_name}'" not in workflow:
        raise ValueError("Workflow signature/package gate differs from preset")
    refs = set(re.findall(r"tests/(android_v\d+_\w+\.py)", workflow))
    wrappers = set(re.findall(r"tests/(android_\w+_ci\.sh)", workflow))
    for name in wrappers:
        text = (root / "tests" / name).read_text()
        if "android_ci_identity.py --version" not in text or re.search(r"android[_-]v\d+", text):
            raise ValueError(f"Stale or unresolved wrapper identity: {name}")
        subprocess.run(["bash", "-n", str(root / "tests" / name)], check=True)
        matches = re.findall(r"android_v\$\{version\}_(\w+\.py)", text)
        if len(matches) != 1:
            raise ValueError(f"Wrapper lacks exact versioned entry point: {name}")
        refs.add(f"android_v{version}_{matches[0]}")
    for name in sorted(refs):
        if not name.startswith(f"android_v{version}_"):
            raise ValueError(f"Stale scenario reference: {name}")
        path = root / "tests" / name
        if literal_package(path) != identity.package:
            raise ValueError(f"Wrong installed package in {name}")
        if f"android-v{version}-" not in path.read_text():
            raise ValueError(f"Stale evidence output in {name}")
    for scenario, markers in ARENA_EVIDENCE.items():
        path = root / "tests" / f"android_v{version}_{scenario}.py"
        text = path.read_text()
        for marker in markers:
            if marker not in text:
                raise ValueError(f"Original arena art evidence changed in {path.name}: {marker}")
    main = (root / "tests/android_smoke.py").read_text()
    if "current_identity().package" not in main or re.search(r"com\.shadow\.siege\.nativev\d+test", main):
        raise ValueError("Main installed smoke must resolve test identity from preset")
    if version>=1510:
        switchback=root/"tests"/f"android_v{version}_crossroads_custom.py"
        if "SS_NATIVE_CROSSROADS_ART res://assets/switchback-siege-painted.webp 1360 1040" not in switchback.read_text():
            raise ValueError("Original Switchback art evidence changed")
    if version>=1530:
        for mode,art in (("vanguard_offline","vanguard-duel-painted.webp 1512 936"),("vanguard_duel_lab","vanguard-duel-painted.webp 1512 936"),("vanguard_grand_lab","vanguard-grand-painted.webp 1536 1536")):
            if ("SS_NATIVE_VANGUARD_ART res://assets/"+art) not in (root/"tests"/f"android_v{version}_{mode}.py").read_text():
                raise ValueError("Original Vanguard art evidence changed")
    if version>=1540:
        for mode in ("vanguard_offline","vanguard_duel_lab","vanguard_grand_lab"):
            if "verify_art=True" not in (root/"tests"/f"android_v{version}_{mode}.py").read_text():raise ValueError("Missing original Vanguard atlas gate")
    if version>=1550:
        for mode in ("vanguard_portrait_offline","vanguard_portrait_lab"):
            if "SS_NATIVE_VANGUARD_ART res://assets/vanguard-emerald-stair-painted.webp 1170 1530" not in (root/"tests"/f"android_v{version}_{mode}.py").read_text():raise ValueError("Missing exact portrait artwork")
    if version>=1560:
        for mode, art in (("vanguard_ranked_duel","vanguard-emerald-stair-painted.webp 1170 1530"),("vanguard_ranked_grand","vanguard-grand-painted.webp 1536 1536")):
            text=(root/"tests"/f"android_v{version}_{mode}.py").read_text()
            if "SS_NATIVE_VANGUARD_ART res://assets/"+art not in text or "verify_art=True" not in text or '"ranked"' not in text:raise ValueError("Missing exact ranked installed proof")
    if version>=1570:
        support=(root/"tests"/f"android_v{version}_vanguard_dawnkeeper.py").read_text()
        if "android_dawnkeeper_harness" not in support or "SS_NATIVE_VANGUARD_ART res://assets/vanguard-emerald-stair-painted.webp 1170 1530" not in support:
            raise ValueError("Missing installed genuine Dawnkeeper scenario")
    if version>=1580:
        vet=(root/"tests"/f"android_v{version}_vanguard_veteran.py").read_text()
        if 'difficulty="veteran"' not in vet or "SS_NATIVE_VANGUARD_ART res://assets/vanguard-emerald-stair-painted.webp 1170 1530" not in vet:
            raise ValueError("Missing installed Veteran proof")
        grand=(root/"tests"/f"android_v{version}_vanguard_ranked_grand.py").read_text()
        duel=(root/"tests"/f"android_v{version}_vanguard_ranked_duel.py").read_text()
        guide=(root/"tests"/f"android_v{version}_vanguard_portrait_offline.py").read_text()
        if "verify_team_ping=True" not in grand or "verify_debrief=True" not in grand or "verify_debrief=True" not in duel or "verify_guide=True" not in guide:
            raise ValueError("Missing native tactics and actual share proof")
    if version>=1610:
        if "verify_forecast=True" not in guide or "verify_warrior_stats=True" not in guide or "verify_squad_cards=True" not in grand:
            raise ValueError("Missing exact warrior comparison, forecast or squad-card proof")
        jade=(root/"tests"/f"android_v{version}_jade_throne.py").read_text()
        if 'tap_then_native_marker(tap,wait,"MODES"' not in jade or 'tap_then_native_marker(tap,wait,"ARMORY"' not in jade:
            raise ValueError("Missing verified emulator-only launcher guard")
    if version>=1620:
        for mode in ("offline","lab"):
            foundry=(root/"tests"/f"android_v{version}_vanguard_foundry_{mode}.py").read_text()
            if 'variant="obsidian-foundry"' not in foundry or "vanguard-obsidian-foundry-painted.webp 1215 1539" not in foundry or "verify_full_map_builder=True" not in foundry:
                raise ValueError("Missing exact Foundry art, camera or Builder evidence")
        if "verify_full_map_builder=True" not in (root/"tests"/f"android_v{version}_vanguard_grand_lab.py").read_text():
            raise ValueError("Missing actual 4v4 full-map and Builder proof")
    if version>=1630:
        for mode in ("offline","private"):
            actual=(root/"tests"/f"android_v{version}_legion_{mode}.py").read_text()
            if "android_legion_harness" not in actual or f"run_{mode}(" not in actual:raise ValueError("Missing exact new Legion installed proof")
    if version>=1634 and "android_legion_pixels_test.py" not in workflow:raise ValueError("Missing installed Legion visual preflight")
    if version>=1640:
        for mode in ("offline","private"):
            actual=(root/"tests"/f"android_v{version}_legion_duel_{mode}.py").read_text()
            if "android_legion_duel_harness" not in actual or f"run_{mode}(" not in actual:raise ValueError("Missing actual Legion Duel installed proof")
    if version>=1651:
        for mode in ("duel","camps"):
            actual=(root/"tests"/f"android_v{version}_legion_ranked_{mode}.py").read_text()
            if "android_legion_ranked_harness" not in actual or "run_ranked(" not in actual:raise ValueError("Missing actual installed local ranked proof")
        for atlas in ("legion-stormshot-atlas.webp","legion-ironclad-atlas.webp"):
            if atlas not in workflow:raise ValueError("Missing original Legion animation APK gate")
    if version>=1658:
        actual=(root/"tests"/f"android_v{version}_legion_showcase.py").read_text()
        if "android_legion_showcase_harness" not in actual or "run_showcase(" not in actual or "legion-frostbow-atlas.webp" not in workflow:raise ValueError("Missing actual installed Legion showcase proof")
    expected=65 if version>=1658 else 64 if version>=1651 else 62 if version>=1640 else 60 if version>=1630 else 58 if version>=1620 else (56 if version>=1580 else (55 if version>=1570 else (54 if version>=1560 else (52 if version>=1550 else (49 if version>=1530 else (46 if version>=1510 else 45))))))
    expected_wrappers=31 if version>=1651 else 29 if version>=1640 else 28 if version>=1630 else 27 if version>=1620 else (26 if version>=1560 else (24 if version>=1550 else (22 if version>=1530 else 20)))
    if len(refs) != expected or len(wrappers) != expected_wrappers:
        raise ValueError(f"Missing scenarios/wrappers: {len(refs)} / {len(wrappers)}")
    print(f"ANDROID_CI_IDENTITY PASS V{version}, {identity.package}, {len(refs)} exact scenarios, {len(wrappers)} dynamic wrappers")

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument("--version", action="store_true")
    group.add_argument("--package", action="store_true")
    group.add_argument("--verify", action="store_true")
    args = parser.parse_args()
    if args.verify:
        verify()
    else:
        identity = current_identity()
        print(identity.version if args.version else identity.package)
