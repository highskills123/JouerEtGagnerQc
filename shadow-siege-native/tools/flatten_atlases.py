"""Normalize the original Shadow Siege SVG atlas viewports for Godot's SVG importer."""
from pathlib import Path
import xml.etree.ElementTree as ET

NS = "{http://www.w3.org/2000/svg}"
ET.register_namespace("", NS[1:-1])
ROOT = Path(__file__).resolve().parents[1] / "assets"

for name in ("hero", "guardian", "enemy"):
    path = ROOT / f"td-{name}-atlas.svg"
    root = ET.parse(path).getroot()
    count = 0
    for child in list(root):
        if child.tag != NS + "svg":
            continue
        x, y = child.attrib.pop("x", "0"), child.attrib.pop("y", "0")
        assert child.attrib.pop("width", "64") == "64"
        assert child.attrib.pop("height", "64") == "64"
        child.attrib.pop("overflow", None)
        child.tag = NS + "g"
        transform = child.attrib.get("transform", "")
        child.attrib["transform"] = f"translate({x},{y}) {transform}".strip()
        count += 1
    ET.ElementTree(root).write(path, encoding="unicode")
    print(f"{name}: {count} normalized frame viewports")
