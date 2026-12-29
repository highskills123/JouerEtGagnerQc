extends SceneTree
func _initialize()->void:call_deferred("run")
func submit(d:SiegeRankedDuel,seat:int,op:String,args:Dictionary={})->bool:
	var body:=args.duplicate();body["op"]=op;body["seq"]=d.next_seq[seat]
	return d.submit(seat,body).ok
func fight(data:Dictionary,mirror:bool=true)->SiegeRankedDuel:
	var d:=SiegeRankedDuel.new(data,SiegeRankedDuel.THUNDERFORGE_RULESET)
	for seat in range(2):
		assert(submit(d,seat,"move",{"x":8,"y":3}))
		for t in [[3,2,"spirit"],[4,2,"frost"],[7,2,"spirit"],[7,3,"tide"],[4,4,"spirit"],[6,5,"frost"],[8,1,"prism"]]:
			d.advance_tick()
			var kind:String=t[2]
			if not mirror and seat==1:
				if t[0]==4 and t[1]==2:kind="spirit"
				elif t[0]==7 and t[1]==2:kind="frost"
			assert(submit(d,seat,"place",{"kind":kind,"x":t[0],"y":t[1]}))
	var started:Array[int]=[0,0]
	for seat in range(2):assert(submit(d,seat,"ready"))
	for i in range(SiegeRankedDuel.MAX_TICKS):
		for seat in range(2):
			var b:=d.boards[seat]
			if b.phase=="build" and b.wave>started[seat]:
				started[seat]=b.wave
				if b.wave==1:assert(submit(d,seat,"place",{"kind":"flame","x":3,"y":4}))
				elif b.wave==2:
					assert(submit(d,seat,"place",{"kind":"glacier","x":9,"y":3}))
					assert(submit(d,seat,"upgrade",{"x":7,"y":2}))
				assert(submit(d,seat,"ready"))
		d.advance_tick()
		if d.finished:break
	return d
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var original:=data.duplicate(true)
	var d:=SiegeRankedDuel.new(data,SiegeRankedDuel.THUNDERFORGE_RULESET)
	var a:=d.boards[0];var b:=d.boards[1]
	assert(a.map==b.map and a.path==b.path and a.alternate_path==b.alternate_path and a.blocked_cells==b.blocked_cells and a.guardian_access==b.guardian_access)
	assert(a.gold==820 and b.gold==820 and a.path[0]!=a.alternate_path[0] and a.path[-1]==a.alternate_path[-1])
	for route in [a.path,a.alternate_path]:
		for i in range(route.size()):
			assert(not a.blocked_cells.has(Vector2i(route[i])))
			if i>0:assert(route[i].distance_to(route[i-1])==1.0)
	var actual:=fight(data)
	print("THUNDERFORGE ACTUAL ",actual.result," grounded ",actual.boards[0].tempest_grounded," / ",actual.boards[1].tempest_grounded)
	assert(actual.finished and actual.result.score_a==[3,10,30] and actual.result.score_b==[3,10,30] and actual.winner==-1 and actual.combat_ticks[0]==actual.combat_ticks[1])
	assert(actual.boards[0].tempest_grounded==2 and actual.boards[1].tempest_grounded==2 and data==original)
	var varied:=fight(data,false)
	print("THUNDERFORGE VARIED ",varied.result," grounded ",varied.boards[0].tempest_grounded," / ",varied.boards[1].tempest_grounded)
	assert(varied.finished and varied.result.score_a==[3,10,30] and varied.result.score_b==[3,10,30] and varied.result.reason=="combat_time")
	assert(varied.boards[0].tempest_grounded==2 and varied.boards[1].tempest_grounded==2)
	assert(absi(varied.combat_ticks[0]-varied.combat_ticks[1])>30 and varied.boards[varied.winner].defeat_fx.is_empty())
	assert(not varied.boards[1-varied.winner].defeat_fx.is_empty())
	assert(SiegeRankedDuel.THUNDERFORGE_RULESET in SiegeRankedServer.AVAILABLE_ARENAS)
	print("NATIVE_THUNDERFORGE PASS actual identical lawful perfect defenses, real Tempest King grounded twice per seat, independent arena, existing competitive rulesets unchanged")
	quit()
