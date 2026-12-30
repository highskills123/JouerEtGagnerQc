import re,unittest
from android_draft_evidence import tower_draw,current_offer

class EvidenceTest(unittest.TestCase):
    def test_exact_draw_end_of_line(self):
        self.assertRegex("I/godot (4732): SS_NATIVE_DRAFT_TOWER_DRAW nova\n",tower_draw("nova"))
        self.assertIsNone(re.search(tower_draw("nova"),"SS_NATIVE_DRAFT_TOWER_DRAW nova_other\n"))
    def test_current_not_previous(self):
        log=("SS_NATIVE_DRAFT_PHASE build 3 275 738\nSS_NATIVE_TOUCH DRAFT_OFFER_ETCHER 360 201\n"
             "SS_NATIVE_DRAFT_PHASE build 4 466 738\nSS_NATIVE_TOUCH DRAFT_OFFER_ETCHER 128 201\n")
        self.assertEqual(re.search(current_offer(4,738,"etcher"),log).groups(),("128","201"))
        self.assertIsNone(re.search(current_offer(5,738,"etcher"),log))
if __name__=="__main__":unittest.main()
