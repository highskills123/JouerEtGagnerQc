"""Verify that a generated milestone APK is signed, separate and self-contained."""
import os
import re
import subprocess
import sys
from pathlib import Path
from zipfile import ZipFile

from prepare_shadow_milestone import milestone_identity

CORE_ASSETS = ("index.html","style.css","config.js","core.js","app.js","tower-defense.js","tower-ui.js",
               "art/td-enemy-atlas.svg","art/td-hero-atlas.svg","art/td-guardian-atlas.svg","art/ss-dawnwatch-keyart.webp") + tuple(f"art/td-realm-{i}.svg" for i in range(20))


def verify_assets(archive, web_root):
    for asset in CORE_ASSETS:
        packaged = archive.read("assets/flutter_assets/assets/web/"+asset)
        if not packaged or packaged != (web_root/asset).read_bytes():
            raise ValueError(f"Missing or stale packaged bytes in {asset}")


def verify(apk, version, build_tools):
    package, label = milestone_identity(version)
    badging=subprocess.check_output([str(build_tools/"aapt"),"dump","badging",str(apk)],text=True)
    expected=rf"^package: name='{re.escape(package)}' versionCode='{version}' versionName='{version}\.0\.0'"
    if not re.search(expected,badging,re.M) or f"application-label:'{label}'" not in badging:
        raise ValueError("Wrong application ID, version or launcher label")
    if not re.search(r"^launchable-activity: name=",badging,re.M):
        raise ValueError("APK has no launchable activity")
    with ZipFile(apk) as archive:
        verify_assets(archive, Path(__file__).resolve().parents[1]/"assets/web")
    cert=subprocess.check_output([str(build_tools/"apksigner"),"verify","--print-certs",str(apk)],text=True)
    print(f"Verified {label} | package {package} | versionCode {version} | {len(CORE_ASSETS)} required web assets")
    print(cert)


if __name__ == "__main__":
    verify(Path(sys.argv[1]),sys.argv[2],Path(os.environ["ANDROID_BUILD_TOOLS"]))
