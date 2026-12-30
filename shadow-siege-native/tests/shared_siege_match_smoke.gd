extends SceneTree
func _initialize()->void:call_deferred("run")
func send(m:SiegeSharedMatch,seat:int,op:String,extra:Dictionary={})->Dictionary:
	var cmd:Dictionary={"seq":m.next_seq[seat],"op":op};cmd.merge(extra)
	return m.submit(seat,cmd)
func legal_pads(m:SiegeSharedMatch,seat:int)->void:
	var b:=m.boards[m.team_of(seat)];var local:=seat%m.team_size
	for purchase in range(5):
		var best:=Vector2i(-1,-1);var best_score:float=-1
		for x in range(b.extent.x):
			for y in range(b.extent.y):
				var cell:=Vector2i(x,y)
				if not b.can_build_for(local,cell) or not b.tower_at(cell).is_empty():continue
				var score:float=0
				for at in b.routes[local]:
					if Vector2(cell).distance_to(at)<=2.65:score+=1
				if score>best_score:best_score=score;best=cell
		assert(best_score>0 and send(m,seat,"place",{"x":best.x,"y":best.y,"kind":"spirit"}).ok)
func run_match(catalog:Dictionary,size:int,draw:bool)->void:
	var m:=SiegeSharedMatch.new(catalog,size)
	for seat in range(size*(2 if draw else 1)):legal_pads(m,seat)
	var a:=m.boards[0];var b:=m.boards[1]
	assert(a.towers.size()==size*5 and b.towers.size()==(size*5 if draw else 0))
	var cell:Vector2i=a.towers[0].cell
	assert(not send(m,1,"sell",{"x":cell.x,"y":cell.y}).ok and a.towers.size()==size*5)
	assert(not m.submit(0,{"seq":0,"op":"ready"}).ok)
	assert(not m.submit(size*2,{"seq":0,"op":"ready"}).ok)
	assert(not m.submit(0,{"seq":m.next_seq[0],"op":"place","x":1,"y":2,"kind":"spirit","gold":100000}).ok)
	for tick in range(SiegeSharedMatch.MAX_TICKS+1):
		if m.phase=="build":
			for seat in range(size*2):
				if not m.ready.has(seat):send(m,seat,"ready")
		m.advance_tick()
		if m.finished:break
	assert(m.finished and m.result.reason=="battle_complete")
	assert(m.winner==(-1 if draw else 0))
	assert(a.lives==a.max_lives and a.phase in ["won","build"])
	print("TRUE_SHARED_MATCH ",size,"v",size," result ",m.result.team_scores)
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	run_match(catalog,2,false);run_match(catalog,4,false);run_match(catalog,2,true)
	var m:=SiegeSharedMatch.new(catalog,4)
	for i in range(4):m.forfeit(i)
	m.advance_tick();assert(m.finished and m.winner==1 and m.result.reason=="team_forfeit")
	var timer:=SiegeSharedMatch.new(catalog,2)
	for i in range(SiegeSharedMatch.ACTIONS_PER_TICK):assert(send(timer,0,"ready").ok)
	assert(send(timer,0,"ready").reason=="rate")
	for i in range(SiegeSharedMatch.BUILD_TICKS-1):timer.advance_tick()
	assert(timer.phase=="build" and timer.build_left==1)
	timer.advance_tick();assert(timer.phase=="wave" and timer.boards[0].wave==1 and timer.boards[1].wave==1)
	print("NATIVE_SHARED_SIEGE_MATCH PASS independent authoritative seats, real shared opposing battles, wins/draw and forfeit")
	quit()
