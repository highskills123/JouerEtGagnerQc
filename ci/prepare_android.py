from pathlib import Path
from xml.etree import ElementTree as ET
import re, shutil
ns='http://schemas.android.com/apk/res/android'
ET.register_namespace('android',ns)
m=Path('android/app/src/main/AndroidManifest.xml')
tree=ET.parse(m)
root=tree.getroot()
a=root.find('application')
a.set('{'+ns+'}label','Play & Earn V4 Test')
a.set('{'+ns+'}icon','@drawable/play_earn_icon')
if not any(e.get('{'+ns+'}name')=='android.permission.INTERNET' for e in root.findall('uses-permission')):
    root.insert(0,ET.Element('uses-permission',{'{'+ns+'}name':'android.permission.INTERNET'}))
ET.SubElement(a,'meta-data',{'{'+ns+'}name':'com.google.android.gms.ads.APPLICATION_ID','{'+ns+'}value':'ca-app-pub-3940256099942544~3347511713'})
tree.write(m,encoding='utf-8',xml_declaration=True)
icon=Path('android/app/src/main/res/drawable/play_earn_icon.xml')
icon.parent.mkdir(parents=True,exist_ok=True)
shutil.copy('android_resources/play_earn_icon.xml',icon)
gradle=Path('android/app/build.gradle.kts')
s=gradle.read_text()
assert re.search(r'applicationId\s*=\s*"com\.bproy\.joueretgagner"',s)
s=re.sub(r'minSdk\s*=\s*flutter\.minSdkVersion','minSdk = 24',s)
# Keep intended official ID untouched in release. Install test build beside old app.
assert 'buildTypes {' in s
s=s.replace('buildTypes {','buildTypes {\n        debug { applicationIdSuffix = ".test" }',1)
gradle.write_text(s)
