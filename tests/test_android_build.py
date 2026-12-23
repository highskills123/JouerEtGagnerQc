"""Android retry wrapper preserves failures and copies only successful builds."""
import os,subprocess,tempfile,unittest
from pathlib import Path
SCRIPT=Path(__file__).resolve().parents[1]/'ci/build_shadow_apk.sh'
class AndroidBuild(unittest.TestCase):
    def run_case(self,mode):
        with tempfile.TemporaryDirectory() as tmp:
            root=Path(tmp)
            flutter=root/'flutter'
            flutter.write_text("""#!/bin/bash
n=0
[[ ! -e count ]] || n=$(cat count)
n=$((n+1)); echo "$n" > count
if [[ "$MOCK_MODE" == permanent ]]; then echo 'Compilation error'; exit 7; fi
if [[ "$MOCK_MODE" == retry && "$n" == 1 ]]; then echo 'Received status code 429'; exit 8; fi
if [[ "$MOCK_MODE" == exhausted ]]; then echo 'Received status code 429'; exit 8; fi
mkdir -p build/app/outputs/flutter-apk
printf apk >build/app/outputs/flutter-apk/app-debug.apk
""");flutter.chmod(0o755)
            env={**os.environ,'PATH':str(root)+':'+os.environ['PATH'],'SHADOW_MILESTONE':'280','SHADOW_ANDROID_RETRY_SECONDS':'0','MOCK_MODE':mode}
            result=subprocess.run(['bash',str(SCRIPT)],cwd=root,env=env,capture_output=True,text=True)
            return result.returncode,int((root/'count').read_text()),(root/'ShadowSiege-V280-Test.apk').exists()
    def test_retry_transient(self):self.assertEqual(self.run_case('retry'),(0,2,True))
    def test_no_retry_permanent(self):self.assertEqual(self.run_case('permanent'),(7,1,False))
    def test_retry_bounded(self):self.assertEqual(self.run_case('exhausted'),(8,3,False))
if __name__=='__main__':unittest.main()
