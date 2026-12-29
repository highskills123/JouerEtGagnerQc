extends SceneTree
var server:SiegeRankedServer
var clients:Array[SiegeRankedClient]=[]
func _initialize()->void:call_deferred("run")
func pump(tick:bool=false)->void:
	server.poll_network()
	for c in clients:c.poll()
	if tick:server.advance_tick()
	OS.delay_msec(1);await process_frame
func until(check:Callable,tick:bool=false,limit:int=1800)->void:
	for i in range(limit):
		await pump(tick)
		if check.call():return
	assert(false,"Missing actual team network state")
func actual_team(size:int,group:Array[SiegeRankedClient],reconnect_one:bool=false)->void:
	for c in group:assert(c.request_team_queue(size))
	await until(func():return group.all(func(c):return not c.team_match_id.is_empty()),true)
	var mid:String=group[0].team_match_id
	var seats:Dictionary={}
	for c in group:
		assert(c.team_match_id==mid and int(c.team_state.team_size)==size and c.team_state.members.size()==size*2 and c.team_profiles.size()==size*2)
		seats[int(c.team_state.seat)]=c
		assert(c.match_id.is_empty() and c.profile.rating==1000 and c.team_state.gold==720)
		for member in c.team_state.members:
			assert(not member.has("gold") and not member.has("towers"))
			assert(member.has("build_ticks")== (int(member.team)==int(c.team_state.team)))
	assert(seats.size()==size*2 and server.team_matches.size()==1 and server.matches.is_empty())
	if reconnect_one:
		var lost:SiegeRankedClient=seats[0]
		var old_id:String=lost.identity.id;var seq:=lost.team_next_seq
		lost.close()
		await until(func():return server.peer_for(old_id)<0,true)
		await until(func():return int(seats[1].team_state.members[0].offline_ticks)>0,true)
		assert(lost.reconnect()==OK)
		await until(func():return lost.team_available and lost.team_match_id==mid and int(lost.team_state.seat)==0 and int(lost.team_state.members[0].offline_ticks)==0,true)
		assert(lost.team_next_seq==seq and lost.identity.id==old_id)
	# Real authenticated fixed signal, visible only to allies. It neither
	# spends resources nor changes any result or opponent board.
	assert(seats[0].team_action("ping",{"kind":"gate_b"}))
	await until(func():return seats[1].team_state.get("team_pings",[]).size()==1,true)
	for seat in range(size):
		await until(func():return seats[seat].team_state.get("team_pings",[]).size()==1,true)
		assert(seats[seat].team_state.team_pings[0].kind=="gate_b" and int(seats[seat].team_state.team_pings[0].seat)==0)
	for seat in range(size,size*2):assert(not seats[seat].team_state.has("team_pings"))
	assert(seats[0].team_state.gold==720 and seats[0].team_state.towers.is_empty())
	# Team A players make actual independently authorized placements; B remains empty.
	for cell in [Vector2i(1,3),Vector2i(2,2),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4)]:
		for seat in range(size):assert(seats[seat].team_action("place",{"kind":"spirit","x":cell.x,"y":cell.y}))
		await until(func():return group.all(func(c):return not c.team_pending),true)
	for seat in range(size):
		await until(func():return seats[seat].team_state.towers.size()>=4,true)
		assert(seats[seat+size].team_state.towers.is_empty() and seats[seat+size].team_state.gold==720)
	for c in group:assert(c.team_action("ready"))
	var saw_wave:=false
	for i in range(SiegeRankedDuel.MAX_TICKS+100):
		await pump(true)
		if group.all(func(c):return not c.team_result.is_empty()):break
		if seats[0].team_state.get("phase")=="wave" and not seats[0].team_state.get("enemies",[]).is_empty():saw_wave=true
	assert(saw_wave and group.all(func(c):return not c.team_result.is_empty()))
	for seat in range(size*2):
		var c:SiegeRankedClient=seats[seat]
		assert(c.team_result.result.winner==0 and c.team_result.result.team_size==float(size) and c.team_result.delta==(16 if seat<size else -16))
		assert(c.team_profile.rating==(1016 if seat<size else 984) and c.profile.rating==1000 and c.team_match_id.is_empty())
		assert(c.team_result.result.team_scores==seats[0].team_result.result.team_scores)
	assert(server.team_matches.is_empty() and server.ladder.matches.is_empty())
	assert(group[0].request_team_ladder(size))
	await until(func():return group[0].team_ladder_rows.size()==size*2)
	print("TEAM_NETWORK ",size,"v",size," ",group[0].team_result.result)
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeRankedServer.new(catalog,SiegeRankedLadder.new("user://network-team-base.json"));assert(server.start(0)==OK)
	for i in range(8):
		var c:=SiegeRankedClient.new("user://network-team-client-%d.json"%i);clients.append(c);assert(c.connect_local(server.port())==OK)
	await until(func():return clients.all(func(c):return c.connected))
	for i in range(8):assert(clients[i].register_player("Network Team %d"%i))
	await until(func():return clients.all(func(c):return c.authenticated and c.team_advertised))
	for c in clients:assert(c.enable_teams())
	await until(func():return clients.all(func(c):return c.team_available))
	# Different pool sizes cannot start or cross-match; explicit cancel.
	assert(clients[0].request_team_queue(2) and clients[1].request_team_queue(4))
	await until(func():return server.team_queue.size()==2,true)
	assert(server.team_matches.is_empty() and clients[0].leave_team_queue() and clients[1].leave_team_queue())
	await until(func():return server.team_queue.is_empty(),true)
	var four:Array[SiegeRankedClient]=[];four.assign(clients.slice(0,4))
	await actual_team(2,four,true)
	await actual_team(4,clients,false)
	assert(server.team_ladder.matches.size()==2 and server.ladder.matches.is_empty())
	for c in clients:c.close()
	server.stop()
	print("NATIVE_TEAM_NETWORK PASS actual independent four/eight WebSocket clients, distinct pools, reconnect, authenticated placement, actual team wins, separate persisted ranking, 1v1 untouched")
	quit()
