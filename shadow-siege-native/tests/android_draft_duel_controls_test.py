import unittest
from android_draft_duel_controls import complete_controls
def block(token=1,round_id=7,phase="build",scroll=1098,complete=True):
    return (f"I/godot: SS_NATIVE_DRAFT_DUEL_CONTROLS {token} {round_id} {phase} {scroll}\n"
            "I/godot: SS_NATIVE_DRAFT_DUEL_SELECTED frost 13 3 false\n"
            "I/godot: SS_NATIVE_TOUCH DUEL_PREV 26 1079\n"
            "I/godot: SS_NATIVE_TOUCH DUEL_NEXT 695 1079\n"
            +(f"I/godot: SS_NATIVE_DRAFT_DUEL_CONTROLS_END {token}\n" if complete else ""))
class TestControls(unittest.TestCase):
    def test_complete(self):
        c=complete_controls(block(),7,"build")
        self.assertEqual(c[:2],(1,1098))
        self.assertIn("DUEL_PREV",c[2])
    def test_partial_new_generation_never_returns_prior(self):
        self.assertIsNone(complete_controls(block()+block(2,complete=False),7,"build"))
        self.assertEqual(complete_controls(block()+block(2),7,"build",after=1)[:2],(2,1098))
    def test_exact_end_and_no_missing_buttons(self):
        self.assertIsNone(complete_controls(block().replace("END 1","END 2"),7,"build"))
        self.assertIsNone(complete_controls(block().replace("DUEL_PREV","MISSING"),7,"build"))
    def test_round_phase_token(self):
        self.assertIsNone(complete_controls(block(),6,"build"))
        self.assertIsNone(complete_controls(block(),7,"wave"))
        self.assertIsNone(complete_controls(block(),7,"build",after=1))
    def test_body_stops_before_later_events(self):
        c=complete_controls(block()+"SS_NATIVE_TOUCH DUEL_ROSTER_FROST 999 999",7,"build")
        self.assertNotIn("999 999",c[2])
if __name__=="__main__":unittest.main()
