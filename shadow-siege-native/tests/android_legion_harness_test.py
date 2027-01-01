import unittest
from android_legion_harness import parse_state,Legion

class TestLegionEvidence(unittest.TestCase):
    def test_state_uses_latest_actual_frame(self):
        a="I/godot: SS_NATIVE_LEGION_STATE offline random 0 0 6 0 build 600 0 0 0 false -1 false vanguard,ranger,bulwark,arcanist,runelord"
        b="I/godot: SS_NATIVE_LEGION_STATE private free 1 2 30 7 wave 145 111 2 5 true 20 false vanguard,ranger,bulwark,arcanist,dawnkeeper,ironclad,windrunner,stormshot,frostbow,emberseer,spearwarden,runelord"
        self.assertEqual(parse_state(a)["gold"],600)
        self.assertEqual(len(parse_state(a)["choices"]),5)
        r=parse_state(a+"\n"+b)
        self.assertEqual((r["team"],r["seat"],r["rounds"],r["owned"],r["ready"],len(r["choices"])),(1,2,30,5,True,12))
    def test_camera_rejects_same_zoom_at_previous_focus(self):
        class Fake(Legion):
            def __init__(self): pass
            def logs(self):
                return "SS_NATIVE_LEGION_CAMERA 2 22.0 6.0 360 590 692 600 false\nSS_NATIVE_LEGION_CAMERA 2 22.0 18.0 360 590 692 600 false"
        self.assertEqual(Fake().camera(2,False,focus=lambda x,y:x>15 and y>9)[:2],(22.0,18.0))
        self.assertEqual(Fake().camera(2,False,focus=lambda x,y:y<9)[:2],(22.0,6.0))
    def test_incomplete_log_rejected(self):
        self.assertEqual(parse_state("SS_NATIVE_LEGION_STATE offline random 0 0"),{})
    def test_free_pick_pages_are_visited_in_both_directions(self):
        class Fake(Legion):
            def __init__(self):
                self.page=0;self.selected="vanguard";self.actions=[];self.marker=0
            def state(self,**expected):
                return {"choices":"vanguard,ranger,bulwark,arcanist,dawnkeeper,ironclad,windrunner,stormshot,frostbow,emberseer,spearwarden,runelord".split(",")}
            def role_page(self):return self.page,3,self.selected
            def logs(self):return "x"*self.marker
            def control(self,tag,after=0):
                self.actions.append(tag);self.marker+=100
                if tag in ("NEXT","PREV"):
                    self.page+=1 if tag=="NEXT" else -1
                    self.selected=self.state()["choices"][self.page*5]
                else:
                    kind=tag.removeprefix("ROLE_").lower()
                    assert kind in self.state()["choices"][self.page*5:self.page*5+5]
                    self.selected=kind
            def wait(self,pattern,timeout=180,after=0):
                import re
                assert re.search(pattern,f"SS_NATIVE_LEGION_ROLE_PAGE {self.page} 3 {self.selected}"),pattern
        f=Fake()
        for kind in ("windrunner","runelord","vanguard"):f.select_role(kind)
        self.assertEqual(f.actions,["NEXT","ROLE_WINDRUNNER","NEXT","ROLE_RUNELORD","PREV","PREV","ROLE_VANGUARD"])
if __name__=="__main__": unittest.main()
