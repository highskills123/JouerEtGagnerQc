"""Ensure the installed Android smoke follows the real native accessibility shortcut."""
import os,sys,tempfile,unittest
from pathlib import Path
from unittest.mock import patch
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'ci'))
with tempfile.TemporaryDirectory() as report:
    with patch.dict(os.environ,{'SHADOW_ANDROID_REPORT':report}):
        import shadow_android_smoke as smoke

class AndroidNavigationTests(unittest.TestCase):
    def test_boss_uses_arcade_shortcut_instead_of_long_hub_scroll(self):
        with patch.object(smoke,'tap') as tap:
            smoke.enter_arcade_challenge(r"^Play jade challenge$")
        self.assertEqual(tap.call_count,2)
        self.assertEqual(tap.call_args_list[0].args,(r"^Arcade$",))
        self.assertEqual(tap.call_args_list[1].args,(r"^Play jade challenge$",))
        self.assertEqual(tap.call_args_list[1].kwargs,{'scroll':'down','tries':18})

    def test_guardian_codex_uses_direct_guide_first(self):
        with patch.object(smoke,'tap') as tap:
            smoke.open_guardian_codex()
        self.assertEqual(tap.call_count,2)
        self.assertEqual(tap.call_args_list[0].args,(r"^Guardian guide [0-9]+ guardians$",))
        self.assertEqual(tap.call_args_list[0].kwargs,{'scroll':'up','tries':20})
        self.assertEqual(tap.call_args_list[1].args,(r"^Open guardian codex$",))
        self.assertEqual(tap.call_args_list[1].kwargs,{'scroll':'down','tries':8})

if __name__=='__main__':
    unittest.main()
