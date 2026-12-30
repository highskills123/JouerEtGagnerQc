import unittest
from android_fusion_evidence import current_build
A="SS_NATIVE_FUSION_BUILD_STATE 0 2 400 0\nSS_NATIVE_FUSION_PAIR 0 2 400 0 4 5\nSS_NATIVE_TOUCH FUSION_PAIR_ANCHOR 200 300\nSS_NATIVE_FUSION_BUILD_END 0 2 400 0\n"
B="SS_NATIVE_FUSION_BUILD_STATE 0 1 400 1\nSS_NATIVE_FUSION_BUILD_END 0 1 400 1\n"
class FusionEvidenceTest(unittest.TestCase):
    def test_complete_pair(self):
        self.assertEqual(current_build(A,0,(0,2,400,0)),{"state":(0,2,400,0),"anchor":("4","5"),"touch":("200","300")})
    def test_later_complete_no_pair(self):
        self.assertIsNone(current_build(A+B,0)["touch"])
    def test_later_partial_rejected(self):
        self.assertIsNone(current_build(A+"SS_NATIVE_FUSION_BUILD_STATE 0 1 400 1\n",0))
    def test_mismatched_generation(self):
        self.assertIsNone(current_build(A.replace("BUILD_END 0 2 400 0","BUILD_END 0 3 400 0"),0))
        self.assertIsNone(current_build(A,1))
    def test_no_orphan_touch(self):
        self.assertIsNone(current_build(A.replace("SS_NATIVE_TOUCH FUSION_PAIR_ANCHOR 200 300\n",""),0))
    def test_actual_v1445_stale_post_draft_anchor(self):
        # Exact failed installed wave seven reflow: the paid state was
        # identical, but its native anchor moved from 294,554 to 283,467.
        old="SS_NATIVE_FUSION_BUILD_STATE 7 16 559 6\nSS_NATIVE_FUSION_PAIR 7 16 559 6 3 4\nSS_NATIVE_TOUCH FUSION_PAIR_ANCHOR 294 554\nSS_NATIVE_FUSION_BUILD_END 7 16 559 6\n"
        choice="SS_NATIVE_DRAFT_CHOICE 8 frost\n"
        self.assertEqual(current_build(old+choice,7)["touch"],("294","554"))
        self.assertIsNone(current_build(old+choice,7,choice="frost"))
        fresh="SS_NATIVE_FUSION_BUILD_STATE 7 16 559 6 frost 91\nSS_NATIVE_FUSION_PAIR 7 16 559 6 3 4 frost 91\nSS_NATIVE_TOUCH FUSION_PAIR_ANCHOR 283 467\nSS_NATIVE_FUSION_BUILD_END 7 16 559 6 frost 91\n"
        self.assertEqual(current_build(old+choice+fresh,7,choice="frost"),{"state":(7,16,559,6),"anchor":("3","4"),"touch":("283","467"),"generation":91})
        self.assertIsNone(current_build(old+choice+fresh.replace("BUILD_END 7 16 559 6 frost 91","BUILD_END 7 16 559 6 frost 92"),7,choice="frost"))
        self.assertIsNone(current_build(old+choice+fresh.replace("PAIR 7 16 559 6 3 4 frost 91","PAIR 7 16 559 6 3 4 frost 90"),7,choice="frost"))
        self.assertIsNone(current_build(old+choice+fresh+"SS_NATIVE_DRAFT_CHOICE 8 frost\n",7,choice="frost"))
        self.assertIsNone(current_build(old+choice+fresh+"SS_NATIVE_FUSION_BUILD_STATE 7 16 559 6 frost 92\n",7,choice="frost"))
if __name__=="__main__":unittest.main()
