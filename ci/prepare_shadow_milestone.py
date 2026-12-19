"""Configure an ephemeral Flutter Android project for a side-by-side milestone."""
import re
import sys
from pathlib import Path

BASE_ID = "com.joueretgagner.jouer_et_gagner"
ADS_ID = "ca-app-pub-3940256099942544~3347511713"


def milestone_identity(version):
    if not re.fullmatch(r'[1-9]\d{0,2}', version):
        raise ValueError("Invalid milestone version")
    return f"{BASE_ID}.ssv{version}test", f"Shadow Siege V{version} Test"


def configure(root, version):
    package, label = milestone_identity(version)
    app = root / "android/app"
    manifest = app / "src/main/AndroidManifest.xml"
    gradle = next((p for p in (app/"build.gradle.kts", app/"build.gradle") if p.is_file()), None)
    if gradle is None:
        raise ValueError("Android platform must be generated before configuring the milestone")
    old_gradle = gradle.read_text(encoding="utf-8")
    match_id = re.compile(r'(?m)^(\s*applicationId\s*(?:=\s*)?)(["\'])([^"\']+)\2')
    matches = list(match_id.finditer(old_gradle))
    if len(matches)!=1 or matches[0].group(3) not in {BASE_ID,package}:
        raise ValueError("Unexpected Android applicationId; refusing to alter it")
    new_gradle = match_id.sub(lambda m: f"{m[1]}{m[2]}{package}{m[2]}",old_gradle)
    xml = manifest.read_text(encoding="utf-8")
    if xml.count("<application")!=1 or xml.count("</application>")!=1:
        raise ValueError("Unexpected Android manifest application block")
    app_label = re.compile(r'(<application\b[^>]*?\bandroid:label\s*=\s*)(["\'])([^"\']*)\2',re.S)
    xml, labels = app_label.subn(lambda m:f"{m[1]}{m[2]}{label}{m[2]}", xml)
    if labels!=1:
        raise ValueError("Android application label was not replaced")
    if "com.google.android.gms.ads.APPLICATION_ID" not in xml:
        xml=xml.replace("</application>", f'<meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="{ADS_ID}" /></application>')
    elif ADS_ID not in xml:
        raise ValueError("Milestone must use the Google test ads application ID")
    if "android.permission.INTERNET" not in xml:
        xml=xml.replace("<application",'<uses-permission android:name="android.permission.INTERNET" /><application',1)
    gradle.write_text(new_gradle,encoding="utf-8")
    manifest.write_text(xml,encoding="utf-8")
    return package


if __name__ == "__main__":
    print(configure(Path.cwd(), sys.argv[1]))
