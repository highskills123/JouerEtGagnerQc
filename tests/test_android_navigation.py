"""Ensure the installed Android smoke follows the real native accessibility shortcut."""
import os,sys,tempfile,unittest
import xml.etree.ElementTree as ET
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

    def test_guardian_codex_uses_direct_arcade_guide(self):
        nodes=[ET.Element('node',{'text':'Compare 27 guardians'})]
        with patch.object(smoke,'tap') as tap, patch.object(smoke,'dump',return_value=nodes), patch.object(smoke,'find') as find:
            smoke.open_guardian_codex()
        self.assertEqual([c.args[0] for c in tap.call_args_list],[r"^Arcade$",r"^Compare [0-9]+ guardians$"])
        self.assertEqual(find.call_args.args,(r"^Close guardian codex$",))

    def test_older_apk_reenters_at_top_and_scrolls_down(self):
        nodes=[ET.Element('node',{'text':'Open Shadow Siege'})]
        with patch.object(smoke,'tap') as tap, patch.object(smoke,'dump',return_value=nodes):
            smoke.open_guardian_codex()
        self.assertEqual([c.args[0] for c in tap.call_args_list],[r"^Arcade$",r"^Open Shadow Siege",r"^Guardian guide [0-9]+ guardians$",r"^Open guardian codex$"])
        self.assertEqual(tap.call_args_list[2].kwargs,{'scroll':'down','tries':12})

if __name__=='__main__':
    unittest.main()
