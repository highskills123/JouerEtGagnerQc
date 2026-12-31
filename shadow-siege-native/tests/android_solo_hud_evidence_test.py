import unittest,re
from android_solo_hud_evidence import expected_meter,verify_hero,paid_summon,draft_values,verify_draft

class SoloHudEvidenceTest(unittest.TestCase):
    def test_actual_values(self):
        self.assertEqual(draft_values("SS_NATIVE_DRAFT_HUD_VALUES 12 15 4 8 800 500\n"),[(12,15,4,8,800,500)])
        self.assertEqual(draft_values("SS_NATIVE_DRAFT_HUD_VALUES 12 15 4 8\n"),[])
        self.assertEqual(expected_meter(2,15),133)
    def test_hero_inconsistent_visible_meter_rejected(self):
        log=("SS_NATIVE_HERO_HUD_VALUES build 12 12 0 1 0 1000 0 0\n"
             "SS_NATIVE_HERO_HUD_VALUES wave 12 12 2 2 60 1000 200 200\n"
             "SS_NATIVE_HERO_HUD_VALUES won 12 12 5 3 110 1000 1000 200\n")
        verify_hero(log)
        with self.assertRaises(AssertionError):verify_hero(log.replace("200 200","600 200"))
        with self.assertRaises(AssertionError):verify_hero(log.replace("2 60","3 60"))
    def test_draft_forecast_and_real_value(self):
        queues=[(6,0,0),(8,0,0),(9,0,1),(9,1,0),(10,0,1),(9,1,0),(10,1,1),(9,2,0)]
        log=("SS_NATIVE_DRAFT_HUD_VALUES 15 15 0 8 1000 0\n"
             "SS_NATIVE_DRAFT_HUD_VALUES 13 15 8 8 867 1000\n"
             "SS_NATIVE_DRAFT_HUD_ART res://assets/hud-gold.svg res://assets/hud-shrine.svg res://assets/hud-wave.svg\n"
             "SS_NATIVE_DRAFT_ACTION_ART res://assets/actions/build-guardian.svg res://assets/actions/march.svg res://assets/actions/spell-rune.svg\n")
        log+="\n".join("SS_NATIVE_DRAFT_FORECAST %d %d %d %d"%(i+1,*row) for i,row in enumerate(queues))
        verify_draft(log,queues,True)
        with self.assertRaises(AssertionError):verify_draft(log.replace("867 1000","867 875"),queues,True)
        with self.assertRaises(AssertionError):verify_draft(log.replace("8 9 2 0","8 9 1 0"),queues,True)
    def test_exact_paid_draw(self):
        pattern=paid_summon(3,9,70)
        self.assertRegex("SS_NATIVE_MAZE_GUARDIAN_FX summon 1 3 9 1 -70 0",pattern)
        self.assertIsNone(re.search(pattern,"SS_NATIVE_MAZE_GUARDIAN_FX summon 1 3 8 1 -70 0"))
        self.assertIsNone(re.search(pattern,"SS_NATIVE_MAZE_GUARDIAN_FX sell 1 3 9 1 70 0"))

if __name__=="__main__":unittest.main()
