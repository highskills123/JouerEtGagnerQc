extends SceneTree
func _initialize()->void:call_deferred("run")
func command(d:SiegeRankedDuel,seat:int,op:String,args:Dictionary={})->Dictionary:
	var body:=args.duplicate()
	body["op"]=op;body["seq"]=d.next_seq[seat]
	return d.submit(seat,body)
func place(d:SiegeRankedDuel,seat:int,x:int,y:int,kind:String)->bool:
	return command(d,seat,"place",{"x":x,"y":y,"kind":kind}).ok
func fight(data:Dictionary,mirror:bool)->SiegeRankedDuel:
	var d:=SiegeRankedDuel.new(data,SiegeRankedDuel.MOONBRIDGE_RULESET)
	var a:Array=[[3,2,"spirit"],[4,5,"spirit"],[6,3,"frost"],[6,4,"spirit"],[7,2,"prism"],[5,1,"blade"]]
	var b:Array=a.duplicate(true)
	if not mirror:
		b[0][2]="frost";b[2][2]="spirit"
	for seat in range(2):
		for t in (a if seat==0 else b):
			assert(place(d,seat,t[0],t[1],t[2]))
	d.advance_tick()
	var started:Array[int]=[0,0]
	for seat in range(2):assert(command(d,seat,"ready").ok)
	for i in range(SiegeRankedDuel.MAX_TICKS):
		for seat in range(2):
			var board:=d.boards[seat]
			if board.phase=="build" and board.wave>started[seat]:
				started[seat]=board.wave
				if board.wave==1:
					assert(place(d,seat,8,4,"flame"))
					place(d,seat,2,5,"spirit")
				if board.wave==2:
					assert(place(d,seat,8,5,"glacier"))
					command(d,seat,"upgrade",{"x":6,"y":4})
				assert(command(d,seat,"ready").ok)
		d.advance_tick()
		if d.finished:break
	return d
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var original:=data.duplicate(true)
	var classic:=SiegeRankedDuel.new(data)
	var d:=SiegeRankedDuel.new(data,SiegeRankedDuel.MOONBRIDGE_RULESET)
	var a:=d.boards[0];var b:=d.boards[1]
	assert(data==original and a.map==b.map and a.path==b.path and a.alternate_path==b.alternate_path and a.blocked_cells==b.blocked_cells)
	assert(a.path!=classic.boards[0].path and a.alternate_path!=classic.boards[0].alternate_path)
	assert(a.gold==720 and b.gold==720 and a.lives==10 and b.lives==10 and a.guardian_access==b.guardian_access and a.guardian_capacity==12)
	assert(a.path[0]!=a.alternate_path[0] and a.path[-1]==a.alternate_path[-1])
	for route in [a.path,a.alternate_path]:
		for i in range(route.size()):
			assert(not a.blocked_cells.has(Vector2i(route[i])) and a.path_cells.has(Vector2i(route[i])))
			if i>0:assert(route[i].distance_to(route[i-1])==1.0)
	assert(not place(d,0,9,0,"spirit") and not place(d,0,8,1,"spirit"))
	var state_a:=d.state_for(0);var state_b:=d.state_for(1)
	assert(state_a.ruleset==SiegeRankedDuel.MOONBRIDGE_RULESET and state_a.forecast==state_b.forecast and state_a.pending_lanes==state_b.pending_lanes)
	var mirrored:=fight(data,true)
	print("MIRROR ACTUAL: ",mirrored.result)
	assert(mirrored.finished and mirrored.winner==-1 and mirrored.combat_ticks[0]==mirrored.combat_ticks[1] and mirrored.boards[0].phase=="won" and mirrored.boards[1].phase=="won")
	var varied:=fight(data,false)
	print("VARIED ACTUAL: ",varied.result)
	assert(varied.finished and varied.result.score_a==[3,10,30] and varied.result.score_b==[3,10,30] and varied.result.ruleset==SiegeRankedDuel.MOONBRIDGE_RULESET)
	assert(varied.result.reason=="combat_time" and varied.winner==0 and varied.combat_ticks[0]<varied.combat_ticks[1])
	assert(classic.state_for(0).ruleset==SiegeRankedDuel.RULESET and data==original)
	print("NATIVE_MOONBRIDGE PASS real identical and varied lawful defenses, both gates, shared shrine, isolated ruleset, original data unchanged")
	quit()
