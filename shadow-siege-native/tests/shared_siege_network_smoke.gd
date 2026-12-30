extends SceneTree
var server:SiegeSharedLabServer
var clients:Array[SiegeSharedLabClient]=[]
var old:SiegeRankedClient
func _initialize()->void:call_deferred("run")
func pump(tick:bool=false)->void:
	server.poll_network()
	for c in clients:c.poll()
	if old!=null:old.poll()
	if tick:server.advance_tick()
	OS.delay_msec(1);await process_frame
func until(check:Callable,tick:bool=false,limit:int=2000)->void:
	for i in range(limit):
		await pump(tick)
		if check.call():return
	print("SHARED_DIAG ",server.shared_queue, " matches ",server.shared_matches.keys()," clients ",clients.map(func(c):return [c.status,c.shared_enabled,c.shared_queued,c.shared_match_id,c.shared_state.get("tick",-1)]))
	assert(false,"Missing real shared network state")
func sector(cell:Vector2i,center:Vector2i,size:int)->int:
	var d:=cell-center
	if maxi(absi(d.x),absi(d.y))<=3:return -1
	if size==2:return 0 if d.x<0 else 1
	if absi(d.x)==absi(d.y):return -1
	if absi(d.x)>absi(d.y):return 0 if d.x<0 else 2
	return 1 if d.y<0 else 3
func choose(c:SiegeSharedLabClient)->Vector2i:
	var geo:=c.shared_geometry;var center:=Vector2i(int(geo.shrine[0]),int(geo.shrine[1]));var seat:=int(c.shared_state.seat);var size:=int(geo.team_size)
	var blocked:Dictionary={}
	for route in geo.routes:
		for p in route:blocked[Vector2i(int(p[0]),int(p[1]))]=true
	for tower in c.shared_state.towers:blocked[Vector2i(int(tower.cell[0]),int(tower.cell[1]))]=true
	var best:=Vector2i(-1,-1);var score:float=-1
	for x in range(int(geo.extent[0])):
		for y in range(int(geo.extent[1])):
			var cell:=Vector2i(x,y)
			var owner:=sector(cell,center,size)
			if blocked.has(cell) or (owner!=seat and owner>=0):continue
			var reach:float=0
			for p in geo.routes[seat]:
				if Vector2(cell).distance_to(Vector2(float(p[0]),float(p[1])))<=2.65:reach+=1
			if reach>score:score=reach;best=cell
	assert(score>0)
	return best
func real_match(size:int,group:Array[SiegeSharedLabClient],reconnect_one:bool)->void:
	for c in group:assert(c.request_shared_queue(size))
	await until(func():return group.all(func(c):return not c.shared_match_id.is_empty()),true)
	var mid:=group[0].shared_match_id;var seats:Dictionary={}
	for c in group:
		assert(c.shared_match_id==mid and c.shared_geometry.routes.size()==size and c.shared_state.gold==720 and c.shared_state.lives==size*10)
		assert(c.profile.rating==1000 and c.team_match_id.is_empty() and c.match_id.is_empty())
		seats[int(c.shared_state.team)*size+int(c.shared_state.seat)]=c
	assert(seats.size()==size*2 and server.shared_matches.size()==1 and server.matches.is_empty() and server.team_matches.is_empty())
	for seat in range(size):
		var c:SiegeSharedLabClient=seats[seat]
		for i in range(5):
			var before:int=c.shared_state.towers.size();var at:=choose(c)
			assert(c.shared_action("place",{"kind":"spirit","x":at.x,"y":at.y}))
			await until(func():return not c.shared_pending and c.shared_state.towers.size()>before,true)
		assert(c.shared_next_seq==5 and int(c.shared_state.gold)==95)
	await until(func():return seats[0].shared_state.towers.size()==size*5,true)
	for seat in range(size):
		await until(func():return seats[seat].shared_state.towers.size()==size*5,true)
		assert(seats[seat+size].shared_state.towers.is_empty() and seats[seat+size].shared_state.gold==720)
	var target:Array=seats[0].shared_state.towers[0].cell
	var ally:SiegeSharedLabClient=seats[1];var seq:=ally.shared_next_seq
	assert(ally.shared_action("sell",{"x":target[0],"y":target[1]}))
	await until(func():return not ally.shared_pending,true)
	assert(ally.shared_next_seq==seq+1 and ally.shared_state.towers.size()==size*5)
	# Raw forged seat/score and mismatched match ID are rejected, not
	# accepted as part of the real network command envelope.
	assert(ally.send({"op":"shared_action","match_id":mid,"command":{"op":"ready","seq":ally.shared_next_seq},"seat":0}))
	await until(func():return ally.status=="Server: shared_not_available",true)
	assert(ally.shared_next_seq==seq+1)
	# A genuine teammate signal is projected only to allies, never rivals.
	var ping_gold:int=int(ally.shared_state.gold)
	assert(ally.shared_action("ping",{"kind":"help","gate":size-1}))
	await until(func():return not ally.shared_pending and seats[0].shared_state.pings.size()==1,true)
	for seat in range(size):
		await until(func():return seats[seat].shared_state.pings.size()==1,true)
		assert(seats[seat].shared_state.pings[0].seat==1 and seats[seat].shared_state.pings[0].gate==size-1 and seats[seat].shared_state.pings[0].kind=="help")
		assert(seats[seat+size].shared_state.pings.is_empty())
	assert(int(ally.shared_state.gold)==ping_gold)
	if reconnect_one:
		var lost:SiegeSharedLabClient=seats[0];var ident:=str(lost.identity.id);var previous_seq:=lost.shared_next_seq
		lost.close()
		await until(func():return server.peer_for(ident)<0,true)
		await until(func():return int(seats[1].shared_state.members[0].offline_ticks)>0,true)
		var deadline:int=server.shared_matches[mid].offline[0]
		old=SiegeRankedClient.new(lost.base_identity_path);assert(old.connect_local(server.port())==OK)
		await until(func():return old.authenticated,true)
		assert(not old.team_advertised and server.shared_matches[mid].offline[0]==deadline and old.match_id.is_empty())
		assert(old.send({"op":"queue"}))
		await until(func():return old.status=="Server: shared_lab_only",true)
		old.close();await until(func():return server.peer_for(ident)<0,true);old=null
		assert(server.shared_matches[mid].offline[0]==deadline)
		assert(lost.reconnect()==OK)
		await until(func():return lost.shared_enabled and lost.shared_match_id==mid and not server.shared_matches[mid].offline.has(0),true)
		assert(lost.shared_next_seq==previous_seq and lost.shared_state.towers.size()==size*5 and int(lost.shared_state.seat)==0)
	# All actual network clients explicitly ready, repeatedly between waves.
	var saw_enemy:=false;var saw_arrow:=false;var saw_shared:=false
	for i in range(SiegeSharedMatch.MAX_TICKS+100):
		for c in group:
			if c.shared_state.get("phase")=="build" and not c.shared_pending and not c.shared_state.members[int(c.shared_state.seat)].ready and not c.shared_match_id.is_empty():c.shared_action("ready")
		await pump(true)
		if group.all(func(c):return not c.shared_result.is_empty()):break
		var a:Dictionary=seats[0].shared_state;var b:Dictionary=seats[1].shared_state
		if a.get("enemies",[]).size()>0:saw_enemy=true
		if a.get("projectiles",[]).size()>0:saw_arrow=true
		if a.tick==b.tick and a.enemies==b.enemies and a.enemies.size()>0:saw_shared=true
	assert(saw_enemy and saw_arrow and saw_shared and group.all(func(c):return not c.shared_result.is_empty()))
	for c in group:
		assert(c.shared_result.winner==0 and c.shared_result.team_size==size and c.shared_result.team_scores==group[0].shared_result.team_scores)
		assert(c.profile.rating==1000 and c.shared_match_id.is_empty())
	assert(server.shared_matches.is_empty() and server.ladder.matches.is_empty() and server.team_ladder.matches.is_empty())
	print("SHARED_NETWORK_REAL ",size,"v",size," ",group[0].shared_result)
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeSharedLabServer.new(catalog,SiegeRankedLadder.new("user://shared-network-isolated.json"));assert(server.start(0)==OK)
	for i in range(8):
		var c:=SiegeSharedLabClient.new("user://shared-network-%d.json"%i);clients.append(c);assert(c.connect_local(server.port())==OK)
	await until(func():return clients.all(func(c):return c.connected))
	for i in range(8):assert(clients[i].register_player("Shared Lab %d"%i))
	await until(func():return clients.all(func(c):return c.authenticated and c.shared_advertised))
	for c in clients:assert(c.enable_shared())
	await until(func():return clients.all(func(c):return c.shared_enabled))
	assert(clients[0].request_shared_queue(2) and clients[1].request_shared_queue(4))
	await until(func():return server.shared_queue.size()==2,true)
	assert(server.shared_matches.is_empty() and clients[0].leave_shared_queue() and clients[1].leave_shared_queue())
	await until(func():return server.shared_queue.is_empty() and clients[0].shared_queued==0 and clients[1].shared_queued==0,true)
	var four:Array[SiegeSharedLabClient]=[];four.assign(clients.slice(0,4))
	await real_match(2,four,true)
	await real_match(4,clients,false)
	for c in clients:c.close()
	server.stop()
	print("NATIVE_SHARED_NETWORK PASS four/eight real WebSocket clients, shared terrain, isolated unranked results, strict ownership and reconnect")
	quit()
