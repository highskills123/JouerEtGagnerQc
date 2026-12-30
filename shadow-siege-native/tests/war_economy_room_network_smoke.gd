extends SceneTree
var server:SiegeTowerWarsLabServer
var clients:Array[SiegeTowerWarsLabClient]=[]
func _initialize()->void:call_deferred("run")
func pump()->void:
	server.poll_network()
	for c in clients:c.poll()
	server.advance_tick();OS.delay_msec(1);await process_frame
func until(check:Callable,limit:int=2400)->void:
	for i in range(limit):
		await pump()
		if check.call():return
	assert(false,"actual economy network state missing")
func choose(c:SiegeTowerWarsLabClient)->Vector2i:
	var g:=c.shared_geometry;var local:=int(c.shared_state.seat);var center:=Vector2i(int(g.shrine[0]),int(g.shrine[1]));var used:Dictionary={}
	for route in g.routes:
		for p in route:used[Vector2i(int(p[0]),int(p[1]))]=true
	for t in c.shared_state.towers:used[Vector2i(int(t.cell[0]),int(t.cell[1]))]=true
	var found:=Vector2i(-1,-1);var high:float=0
	for x in range(int(g.extent[0])):
		for y in range(int(g.extent[1])):
			var p:=Vector2i(x,y)
			if used.has(p) or SiegeSharedBoard.sector_at(p,center,int(g.team_size))!=local:continue
			var points:float=0
			for at in g.routes[local]:
				if Vector2(p).distance_to(Vector2(at[0],at[1]))<=2.65:points+=1
			if points>high:high=points;found=p
	return found
func ready_group(group:Array)->void:
	for c in group:
		if not c.shared_match_id.is_empty() and c.shared_state.phase=="build" and not c.shared_pending and not c.shared_state.members[int(c.shared_state.seat)].ready:c.shared_action("ready")
func play(size:int)->void:
	var group:=clients.slice(0,size*2);var host:=clients[0]
	assert(host.create_private_room(size,false,false,true))
	await until(func():return not host.private_room.is_empty())
	var code:String=host.private_room.code;assert(host.private_room.economy and not host.private_room.can_start)
	# Old shaped Tower Wars capability stays eligible for Classic queue,
	# not an economy room or any unexpected economy snapshot.
	assert(clients[8].join_private_room(code))
	for i in range(15):await pump()
	assert(clients[8].private_room.is_empty())
	for i in range(1,group.size()):
		assert(group[i].join_private_room(code,0 if i<size else 1))
		await until(func():return not group[i].private_room.is_empty())
	await until(func():return group.all(func(c):return c.private_room.full))
	assert(host.private_room.can_start and not group[1].start_private_room() and host.start_private_room())
	await until(func():return group.all(func(c):return not c.shared_match_id.is_empty()))
	for i in range(group.size()):
		var c:SiegeTowerWarsLabClient=group[i];assert(c.shared_state.tower_wars.ruleset==SiegeWarEconomyMatch.ECONOMY_RULESET and int(c.shared_geometry.waves)==6 and int(c.shared_state.team)==(0 if i<size else 1))
		for j in range(4):
			var p:=choose(c);var previous:int=c.shared_state.towers.size();assert(p.x>=0 and c.shared_action("place",{"kind":"spirit","x":p.x,"y":p.y}))
			await until(func():return not c.shared_pending and c.shared_state.towers.size()>previous)
	for i in range(7000):
		ready_group(group);await pump()
		if host.shared_state.phase=="build" and int(host.shared_state.wave)==1:break
	assert(host.shared_state.phase=="build" and int(host.shared_state.wave)==1)
	# Both sides invest; authority must debit once, expose only their own
	# new rate and pay exactly on clearance, never because a client claims it.
	for i in [0,size]:
		var c:SiegeTowerWarsLabClient=group[i];var original:int=int(c.shared_state.gold)
		assert(c.shared_action("send",{"kind":"scout","gate":0}))
		await until(func():return not c.shared_pending and int(c.shared_state.tower_wars.income)==12)
		assert(int(c.shared_state.gold)==original-65 and int(c.shared_state.tower_wars.income_paid)==0)
	for i in range(8000):
		ready_group(group);await pump()
		if host.shared_state.phase=="build" and int(host.shared_state.wave)==2:break
	assert(host.shared_state.phase=="build" and int(host.shared_state.wave)==2 and int(host.shared_state.tower_wars.income_paid)==12 and int(group[size].shared_state.tower_wars.income_paid)==12 and int(group[1].shared_state.tower_wars.income_paid)==0)
	for i in range(SiegeWarEconomyMatch.ECONOMY_TICKS):
		ready_group(group);await pump()
		if group.all(func(c):return not c.shared_result.is_empty()):break
	assert(group.all(func(c):return c.shared_result==host.shared_result and c.profile.rating==1000))
	assert(host.shared_result.ruleset==SiegeWarEconomyMatch.ECONOMY_RULESET and server.ladder.matches.is_empty())
	assert(int(host.shared_result.team_scores[0][0])==6 and int(host.shared_result.team_scores[1][0])==6 and int(host.shared_state.tower_wars.income_paid)==48 and int(group[size].shared_state.tower_wars.income_paid)==48)
	print("WAR_ECONOMY_ROOM_REAL ",size,"v",size," ",host.shared_result," income ",host.shared_state.tower_wars.income_paid)
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeTowerWarsLabServer.new(catalog,SiegeRankedLadder.new("user://economy-room-ladder.json"));assert(server.start(0)==OK)
	for i in range(9):
		var c:=SiegeTowerWarsLabClient.new("user://economy-room-peer-%d.json"%i);clients.append(c);assert(c.connect_local(server.port())==OK)
	await until(func():return clients.all(func(c):return c.connected))
	for i in range(9):assert(clients[i].register_player("Economy Player %d"%i))
	await until(func():return clients.all(func(c):return c.authenticated and c.economy_advertised))
	clients[8].economy_advertised=false
	for c in clients:assert(c.enable_shared())
	await until(func():return clients.all(func(c):return c.shared_enabled))
	await play(2);await play(4)
	assert(clients[8].request_shared_queue(4));await until(func():return clients[8].shared_queued==4)
	assert(clients[8].leave_shared_queue())
	for c in clients:c.close()
	server.stop()
	print("NATIVE_WAR_ECONOMY_ROOM PASS actual authenticated slots, old-client rejection, paid summons and earned income, same true unranked results")
	quit()
