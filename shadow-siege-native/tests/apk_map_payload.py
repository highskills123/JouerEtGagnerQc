"""Check actual packaged 25 full-sized imported terrain payloads in signed APK."""
from pathlib import Path
import sys
import zipfile

names = [
    "sakura-gate", "moon-district", "crimson-shrine", "frozen-peaks",
    "spirit-forest", "void-citadel", "neon-harbor", "ashen-temple",
    "jade-labyrinth", "crystal-abyss", "scarlet-skyline", "eclipse-throne",
    "aurora-observatory", "clockwork-bastion", "celestial-archive",
    "frostspire-citadel", "emberglass-palace", "prismforge-bastion",
    "dawnwatch-keep", "lunarglass-observatory", "briar-crown-garden",
    "abyssal-harbor", "coral-sanctum", "opal-cathedral", "threefold-citadel",
]
apk = Path(sys.argv[1])
with zipfile.ZipFile(apk) as z:
    sizes = {}
    for name in names:
        candidates = [
            e for e in z.infolist()
            if f"/{name}-painted.webp-" in e.filename and e.filename.endswith(".ctex")
        ]
        assert candidates, name
        # Full-resolution terrain is larger than its separate tiny preview.
        full = max(candidates, key=lambda e: e.file_size)
        assert full.file_size >= 500_000, (name, full.file_size)
        sizes[name] = full.file_size
    total = sum(sizes.values())
    print("Actual APK terrain payload (25 full textures):", total, "bytes")
    print("Previous lossless source import payload:", 72_300_012, "bytes")
    print("Signed APK total:", apk.stat().st_size, "bytes")
    assert total <= 25_500_000, total
