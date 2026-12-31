"""Roll only Android test identity tokens, never unrelated gameplay numbers."""
from pathlib import Path
import argparse
import re

from android_ci_identity import ROOT, current_identity

def display(version):
    return f"{version//1000}.{version//100%10}.{version%100:02d}-native-test"

def roll_text(text, old, new):
    # The art width 1402, a cost, or a coordinate is not a release number.
    # Explicit version tokens only; preserve every unadorned numeric literal.
    pairs = (
        (f"nativev{old}test", f"nativev{new}test"),
        (f"android_v{old}_", f"android_v{new}_"),
        (f"v{old}-", f"v{new}-"),
        (f"V{old}-", f"V{new}-"),
        (f"versionCode='{old}'", f"versionCode='{new}'"),
        (f"version/code={old}\n", f"version/code={new}\n"),
        (display(old), display(new)),
    )
    for source, target in pairs:
        text = text.replace(source, target)
    text = re.sub(rf"(name: Shadow Siege native Android V){old}(?=\s|$)", rf"\g<1>{new}", text)
    return text

def roll(root, new):
    old = current_identity(root).version
    if new <= old:
        raise ValueError("Next evidence package must advance")
    workflow = root.parent / ".github/workflows/shadow-siege-native-android.yml"
    preset = root / "export_presets.cfg"
    scenarios = sorted((root / "tests").glob(f"android_v{old}_*.py"))
    expected=65 if old>=1658 else 64 if old>=1651 else 62 if old>=1640 else 60 if old>=1630 else 58 if old>=1620 else (56 if old>=1580 else (55 if old>=1570 else (54 if old>=1560 else (52 if old>=1550 else (49 if old>=1530 else (46 if old>=1510 else 45))))))
    if len(scenarios) != expected:
        raise ValueError(f"Expected {expected} prior scenarios")
    planned = {workflow:roll_text(workflow.read_text(),old,new),preset:roll_text(preset.read_text(),old,new)}
    for source in scenarios:
        dest = source.with_name(source.name.replace(f"android_v{old}_", f"android_v{new}_"))
        if dest.exists():
            raise ValueError(f"Refusing to overwrite existing next scenario: {dest.name}")
        planned[dest] = roll_text(source.read_text(), old, new)
    for path, contents in planned.items():
        path.write_text(contents)

if __name__ == "__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("--next",type=int,required=True)
    args=parser.parse_args()
    roll(ROOT,args.next)
