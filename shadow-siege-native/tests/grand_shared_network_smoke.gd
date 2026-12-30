extends SceneTree
var server:SiegeSharedLabServer
var clients:Array[SiegeSharedLabClient]=[]
func _initialize()->void:call_deferred("run")
func pump()->void:
	server.poll_network()
	for c in clients:c.poll()
	server.advance_tick();OS.delay_msec(1);await process_frame
func until(check:Callable,limit:int=2200)->void:
	for i in range(limit):
		await pump()
		if check.call():return
	assert(false,"Grand authenticated network state missing")
func choose(c:SiegeSharedLabClient)->Vector2i:
	var g:=c.shared_geometry;var seat:=int(c.shared_state.seat);var center:=Vector2i(int(g.shrine[0]),int(g.shrine[1]))
	var used:Dictionary={}
	for route in g.routes:
		for p in route:used[Vector2i(int(p[0]),int(p[1]))]=true
	for t in c.shared_state.towers:used[Vector2i(int(t.cell[0]),int(t.cell[1]))]=true
	var best:=Vector2i(-1,-1);var high:=0.0
	for x in range(int(g.extent[0])):
		for y in range(int(g.extent[1])):
			var p:=Vector2i(x,y);var owner:=SiegeSharedBoard.sector_at(p,center,4)
			if used.has(p) or (owner>=0 and owner!=seat):continue
			var score:=0.0
			for q in g.routes[seat]:
				if Vector2(p).distance_to(Vector2(float(q[0]),float(q[1])))<=2.65:score+=1
			if score>high:high=score;best=p
	return best
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeSharedLabServer.new(data,SiegeRankedLadder.new("user://grand-ladder-isolated.json"));assert(server.start(0)==OK)
	for i in range(9):
		var c:=SiegeSharedLabClient.new("user://grand-peer-%d.json"%i);clients.append(c);assert(c.connect_local(server.port())==OK)
	await until(func():return clients.all(func(c):return c.connected))
	for i in range(9):assert(clients[i].register_player("Grand Player %d"%i))
	await until(func():return clients.all(func(c):return c.authenticated and c.grand_advertised))
	for c in clients:assert(c.enable_shared())
	await until(func():return clients.all(func(c):return c.shared_enabled))
	var ordinary:=clients[8];assert(ordinary.request_shared_queue(4))
	await until(func():return ordinary.shared_queued==4 and not ordinary.grand_queued)
	var group:=clients.slice(0,8)
	for c in group:assert(c.request_grand_queue())
	await until(func():return group.all(func(c):return not c.shared_match_id.is_empty()))
	assert(ordinary.shared_match_id.is_empty() and ordinary.shared_queued==4 and not ordinary.grand_queued)
	var mid:String=group[0].shared_match_id;var seats:Dictionary={}
	for c in group:
		assert(c.shared_match_id==mid and c.shared_state.grand and c.shared_geometry.name==SiegeGrandSharedBoard.GRAND_NAME and Vector2i(c.shared_geometry.extent[0],c.shared_geometry.extent[1])==Vector2i(27,27))
		assert(c.shared_state.gold==720 and c.profile.rating==1000 and c.shared_geometry.routes.size()==4)
		seats[int(c.shared_state.team)*4+int(c.shared_state.seat)]=c
	assert(seats.size()==8 and server.shared_matches.size()==1)
	for k in range(8):
		var c:SiegeSharedLabClient=seats[k];var side:=k/4
		for member in c.shared_state.members:
			var friend:SiegeSharedLabClient=seats[int(side)*4+int(member.seat)]
			assert(member.name==friend.profile.name and not member.has("id") and not member.has("token"))
		var rival:SiegeSharedLabClient=seats[(1-int(side))*4]
		assert(not c.shared_state.members.any(func(member):return member.name==rival.profile.name))
		var malformed:=c.shared_state.duplicate(true);malformed.members[0]["name"]="evil\nname";assert(not SiegeSharedWire.frame(malformed,c.shared_geometry))
		malformed.members[0]["name"]="x".repeat(21);assert(not SiegeSharedWire.frame(malformed,c.shared_geometry))
		malformed.members[0]["name"]="Valid_Name";assert(SiegeSharedWire.frame(malformed,c.shared_geometry))
	assert(ordinary.leave_shared_queue());await until(func():return ordinary.shared_queued==0)
	for seat in range(8):
		var c:SiegeSharedLabClient=seats[seat]
		for i in range(5 if seat<4 else 3):
			var at:=choose(c);var count:int=c.shared_state.towers.size();assert(at.x>=0 and c.shared_action("place",{"kind":"spirit","x":at.x,"y":at.y}))
			await until(func():return not c.shared_pending and c.shared_state.towers.size()>count)
	var lost:SiegeSharedLabClient=seats[0];var account:=str(lost.identity.id);var seq:=lost.shared_next_seq;var gold:=int(lost.shared_state.gold)
	lost.close();await until(func():return server.peer_for(account)<0)
	await until(func():return int(seats[1].shared_state.members[0].offline_ticks)>0)
	assert(lost.reconnect()==OK)
	await until(func():return lost.shared_enabled and lost.shared_match_id==mid and lost.shared_state.grand and not server.shared_matches[mid].offline.has(0))
	assert(lost.shared_next_seq==seq and int(lost.shared_state.gold)==gold and lost.shared_state.members[0].name==lost.profile.name)
	var lanes:Dictionary={};var seen_boss:=false
	for i in range(SiegeSharedMatch.MAX_TICKS+200):
		for c in group:
			if not c.shared_match_id.is_empty() and c.shared_state.phase=="build" and not c.shared_pending and not c.shared_state.members[int(c.shared_state.seat)].ready:c.shared_action("ready")
		await pump()
		if group.all(func(c):return not c.shared_result.is_empty()):break
		for e in seats[0].shared_state.get("enemies",[]):
			lanes[int(e.lane)]=true
			if e.kind=="sovereign":seen_boss=true
	assert(group.all(func(c):return not c.shared_result.is_empty() and c.shared_result.arena=="grand" and c.shared_result==seats[0].shared_result and c.profile.rating==1000))
	assert(lanes.size()==4 and seen_boss and server.shared_matches.is_empty() and server.team_ladder.matches.is_empty())
	for c in clients:c.close()
	server.stop()
	var practice:=SiegeSharedPracticeClient.new("user://grand-practice-fixture.json");practice.initialize_practice(data)
	assert(practice.request_grand_queue() and practice.ws==null and practice.game.grand_shared and practice.shared_state.grand)
	var pad:=choose(practice);assert(practice.shared_action("place",{"kind":"spirit","x":pad.x,"y":pad.y}) and practice.shared_state.gold==595)
	var wars:=SiegeTowerWarsPracticeClient.new("user://grand-wars-fixture.json");wars.initialize_practice(data);assert(not wars.grand_advertised and not wars.request_grand_queue())
	print("NATIVE_GRAND_SHARED_NETWORK PASS eight real authenticated separate Grand sockets plus isolated standard queue, real paid formations, reconnect, four live lanes, true same unranked result and offline practice")
	quit()
