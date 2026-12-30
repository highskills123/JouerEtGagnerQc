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
if __name__=="__main__":unittest.main()
