extends SceneTree
## Same five native Android pad coordinates and peer-only sector heuristic
## as the installed Grand fixture, using the authoritative live rules.
func _initialize()->void:call_deferred("run")
func send(m:SiegeSharedMatch,seat:int,op:String,extra:Dictionary={})->bool:
	var cmd:=extra.duplicate();cmd["op"]=op;cmd["seq"]=m.next_seq[seat]
	return m.submit(seat,cmd).ok
func choose(b:SiegeSharedBoard,seat:int)->Vector2i:
	var best:=Vector2i(-1,-1);var score:float=-1
	for x in range(b.extent.x):
		for y in range(b.extent.y):
			var p:=Vector2i(x,y)
			if b.sector_for(p)!=seat or not b.can_build_for(seat,p) or not b.tower_at(p).is_empty():continue
			var n:=0.0
			for at in b.routes[seat]:
				if Vector2(p).distance_to(at)<=2.65:n+=1
			if n>score:score=n;best=p
	return best
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var m:=SiegeSharedMatch.new(data,4,true);var b:=m.boards[0]
	for p in SiegeSharedLobby.touch_report_pads(27):assert(send(m,0,"place",{"kind":"spirit","x":p.x,"y":p.y}))
	for seat in range(1,4):
		for i in range(5):
			var p:=choose(b,seat);assert(p.x>=0 and send(m,seat,"place",{"kind":"spirit","x":p.x,"y":p.y}))
	for seat in range(4):assert(b.owned_count(seat)==5 and b.seat_gold[seat]==95)
	assert(m.boards[1].towers.is_empty())
	var seen:Dictionary={};var actual_shot:=false;var signaled:=false
	for i in range(SiegeSharedMatch.MAX_TICKS):
		if m.phase=="build":
			for seat in range(8):
				if not m.ready.has(seat):assert(send(m,seat,"ready"))
		m.advance_tick()
		for e in b.enemies:seen[e.lane]=true
		for shot in b.arrows:
			if shot.source.type=="spirit":actual_shot=true
		if actual_shot and not signaled:
			assert(send(m,0,"ping",{"kind":"help","gate":3}))
			assert(m.signals_for(0).size()==1 and m.signals_for(1).is_empty())
			signaled=true
		if m.finished:break
	assert(m.finished and m.winner==0 and m.result.arena=="grand" and int(m.result.team_scores[0][1])>0 and seen.size()==4 and actual_shot and signaled)
	print("NATIVE_GRAND_ANDROID_FORMATION PASS exact Android pads and peer sector choices, 20 paid allied towers, 4 active lanes, actual Spirit shot and private signal, true server result ",m.result)
	quit()
