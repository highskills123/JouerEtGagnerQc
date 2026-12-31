import unittest
from android_legion_harness import parse_state

class TestLegionEvidence(unittest.TestCase):
    def test_state_uses_latest_actual_frame(self):
        a="I/godot: SS_NATIVE_LEGION_STATE offline random 0 0 6 0 build 600 0 0 0 false -1 false vanguard,ranger,bulwark,arcanist,runelord"
        b="I/godot: SS_NATIVE_LEGION_STATE private free 1 2 30 7 wave 145 111 2 5 true 20 false vanguard,ranger,bulwark,arcanist,dawnkeeper,ironclad,windrunner,stormshot,frostbow,emberseer,spearwarden,runelord"
        self.assertEqual(parse_state(a)["gold"],600)
        self.assertEqual(len(parse_state(a)["choices"]),5)
        r=parse_state(a+"\n"+b)
        self.assertEqual((r["team"],r["seat"],r["rounds"],r["owned"],r["ready"],len(r["choices"])),(1,2,30,5,True,12))
    def test_incomplete_log_rejected(self):
        self.assertEqual(parse_state("SS_NATIVE_LEGION_STATE offline random 0 0"),{})
if __name__=="__main__": unittest.main()
