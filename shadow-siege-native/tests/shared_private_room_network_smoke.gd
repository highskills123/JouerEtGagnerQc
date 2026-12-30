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
	assert(false,"private room network state missing")
func choose(c:SiegeSharedLabClient)->Vector2i:
	var g:=c.shared_geometry;var seat:=int(c.shared_state.seat);var center:=Vector2i(int(g.shrine[0]),int(g.shrine[1]))
	var used:Dictionary={}
	for route in g.routes:
		for p in route:used[Vector2i(int(p[0]),int(p[1]))]=true
	for tower in c.shared_state.towers:used[Vector2i(int(tower.cell[0]),int(tower.cell[1]))]=true
	var best:=Vector2i(-1,-1);var high:float=-1
	for x in range(int(g.extent[0])):
		for y in range(int(g.extent[1])):
			var p:=Vector2i(x,y)
			if used.has(p) or SiegeSharedBoard.sector_at(p,center,int(g.team_size))!=seat:continue
			var score:float=0
			for q in g.routes[seat]:
				if Vector2(p).distance_to(Vector2(q[0],q[1]))<=2.65:score+=1
			if score>high:high=score;best=p
	return best
func play(size:int,grand:bool)->void:
	var host:=clients[0];assert(host.create_private_room(size,grand))
	await until(func():return not host.private_room.is_empty())
	var code:String=host.private_room.code;assert(not host.private_room.can_start and not host.request_shared_queue(size))
	var group:=clients.slice(0,size*2)
	# Ninth standard queue is deliberately excluded. Explicit team slots
	# assign the first half as allies instead of queue's alternating order.
	for i in range(1,group.size()):
		assert(group[i].join_private_room(code,0 if i<size else 1))
		await until(func():return not group[i].private_room.is_empty())
	await until(func():return group.all(func(c):return c.private_room.full))
	assert(host.private_room.can_start and not group[1].start_private_room() and not group[1].request_grand_queue())
	for c in group:
		assert(SiegeSharedWire.private_room(c.private_room) and c.private_room.members.size()==size*2)
		var invalid:Dictionary=c.private_room.duplicate(true);invalid.members[0]["id"]="private";assert(not SiegeSharedWire.private_room(invalid))
	assert(host.start_private_room())
	await until(func():return group.all(func(c):return not c.shared_match_id.is_empty()))
	var mid:=host.shared_match_id
	for i in range(group.size()):
		var c:SiegeSharedLabClient=group[i]
		assert(c.shared_match_id==mid and c.private_room.is_empty() and int(c.shared_state.team)==(0 if i<size else 1) and int(c.shared_state.seat)==i%size and bool(c.shared_state.get("grand",false))==grand)
		assert(c.profile.rating==1000 and c.shared_queued==0)
	assert(server.private_rooms.is_empty() and clients[8].shared_queued==4 and clients[8].shared_match_id.is_empty())
	for i in range(size):
		var c:SiegeSharedLabClient=group[i]
		for z in range(5):
			var p:=choose(c);var prior:int=c.shared_state.towers.size();assert(p.x>=0 and c.shared_action("place",{"kind":"spirit","x":p.x,"y":p.y}))
			await until(func():return not c.shared_pending and c.shared_state.towers.size()>prior)
	for i in range(SiegeSharedMatch.MAX_TICKS+200):
		for c in group:
			if not c.shared_match_id.is_empty() and c.shared_state.phase=="build" and not c.shared_pending and not c.shared_state.members[int(c.shared_state.seat)].ready:c.shared_action("ready")
		await pump()
		if group.all(func(c):return not c.shared_result.is_empty()):break
	assert(group.all(func(c):return c.shared_result==host.shared_result and c.profile.rating==1000))
	assert(int(host.shared_result.winner)==0 and (host.shared_result.get("arena","")=="grand")==grand and server.team_ladder.matches.is_empty())
	print("PRIVATE_ROOM_REAL ",size,"v",size," grand ",grand," actual explicit slots and match result ",host.shared_result)
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"));server=SiegeSharedLabServer.new(catalog,SiegeRankedLadder.new("user://private-room-proof-ladder.json"));assert(server.start(0)==OK)
	for i in range(9):
		var c:=SiegeSharedLabClient.new("user://room-peer-%d.json"%i);clients.append(c);assert(c.connect_local(server.port())==OK)
	await until(func():return clients.all(func(c):return c.connected))
	for i in range(9):assert(clients[i].register_player("Room Player %d"%i))
	await until(func():return clients.all(func(c):return c.authenticated and c.private_room_advertised))
	for c in clients:assert(c.enable_shared())
	await until(func():return clients.all(func(c):return c.shared_enabled))
	assert(clients[8].request_shared_queue(4));await until(func():return clients[8].shared_queued==4)
	await play(2,false);await play(4,true)
	assert(clients[8].leave_shared_queue())
	await until(func():return clients[8].shared_queued==0)
	# The host disconnect while waiting migrates to remaining real player.
	assert(clients[0].create_private_room(2));await until(func():return not clients[0].private_room.is_empty())
	assert(clients[1].join_private_room(clients[0].private_room.code));await until(func():return not clients[1].private_room.is_empty())
	clients[0].close();await until(func():return clients[1].private_room.members.any(func(m):return m.you and m.host))
	assert(clients[1].leave_private_room());await until(func():return clients[1].private_room.is_empty() and server.private_rooms.is_empty())
	for c in clients:c.close()
	server.stop()
	print("NATIVE_SHARED_PRIVATE_ROOM_NETWORK PASS authenticated local invitations, explicit team seats, host-only starts, 2v2/Grand actual victories, isolated queue, host migration and no ranked points")
	quit()
