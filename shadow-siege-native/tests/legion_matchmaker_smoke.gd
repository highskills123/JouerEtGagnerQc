extends SceneTree
func _initialize()->void:call_deferred("run")
func e(id:String,n:int,p:String,r:int,t:int)->Dictionary:return {"account":id,"size":n,"policy":p,"rating":r,"joined":t}
func run()->void:
	var pool:Array=[]
	for i in range(8):pool.append(e("team%d"%i,4,"random",1000+[0,10,20,30,40,50,60,70][i],0))
	pool.append(e("duel1",1,"free",1000,0));pool.append(e("duel2",1,"free",1040,1))
	pool.append(e("unpaired",1,"random",1050,2));pool.append(e("wrong_policy",4,"free",1000,3))
	var groups:=SiegeLegionMatchmaker.select_groups(pool,10)
	assert(groups.size()==2 and groups[1].size==4 and groups[1].policy=="random" and groups[1].gap==0)
	assert(groups[0].size==1 and groups[0].policy=="free" and groups[0].accounts==["duel2","duel1"])
	assert(groups[1].accounts.size()==8 and not "wrong_policy" in groups[1].accounts)
	assert(SiegeLegionMatchmaker.select_groups(pool,10)==groups)
	var invalid:=pool.duplicate(true);invalid.append(pool[0].duplicate());assert(SiegeLegionMatchmaker.select_groups(invalid,10).is_empty())
	invalid=pool.duplicate(true);invalid[0].rating=-1;assert(SiegeLegionMatchmaker.select_groups(invalid,10).is_empty())
	var far:=[e("old",1,"random",1000,0),e("new",1,"random",1400,1800)]
	assert(SiegeLegionMatchmaker.select_groups(far,1800).is_empty())
	assert(SiegeLegionMatchmaker.select_groups(far,4800).size()==1)
	var blocked:=[e("old-high",1,"free",1800,0),e("new1",1,"free",1000,10),e("new2",1,"free",1030,11)]
	assert(SiegeLegionMatchmaker.select_groups(blocked,20)[0].accounts==["new2","new1"])
	var sample:=[e("a",4,"free",1120,0),e("b",4,"free",1010,0),e("c",4,"free",1075,0),e("d",4,"free",1080,0),e("e",4,"free",1030,0),e("f",4,"free",1000,0),e("g",4,"free",1040,0),e("h",4,"free",1095,0)]
	var res:=SiegeLegionMatchmaker.select_groups(sample,2)[0]
	assert(res.gap<=10 and res.max_lane_gap<=100)
	print("LEGION_MATCHMAKER PASS independent four pools, deterministic balanced teams, waiting range and duplicate account rejection; old unmatched seat does not block other matches")
	quit()
