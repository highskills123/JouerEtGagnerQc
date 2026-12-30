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
	assert(false,"Missing actual invited team state")
func party_match(size:int,group:Array[SiegeRankedClient])->void:
	assert(group[0].create_team_party(size) and group[size].create_team_party(size))
	await until(func():return not group[0].team_party.is_empty() and not group[size].team_party.is_empty())
	var code_a:String=group[0].team_party.code;var code_b:String=group[size].team_party.code
	assert(code_a!=code_b and code_a.length()==12 and code_b.length()==12)
	for i in range(1,size):
		assert(group[i].join_team_party(code_a) and group[size+i].join_team_party(code_b))
	await until(func():return group.all(func(c):return c.team_party.get("members",[]).size()==size))
	for c in group:
		assert(not c.request_team_queue(size))
		for row in c.team_party.members:assert(not row.has("id") and not row.has("token") and not row.has("account"))
	assert(not group[1].queue_team_party())
	assert(not group[0].queue_team_party(true))
	for c in group:assert(c.set_team_party_mixed(true))
	await until(func():return group.all(func(c):return c.team_party.mixed_ready))
	assert(group[1].set_team_party_mixed(false))
	await until(func():return not group[0].team_party.mixed_ready)
	assert(not group[0].queue_team_party(true))
	# Old clients can still choose Sakura; mixed cannot be forced on a member.
	for c in group:assert(c.set_team_party_mixed(false))
	await until(func():return group.all(func(c):return c.team_party.mixed_count==0))
	assert(group[0].queue_team_party())
	await until(func():return group[1].team_party.get("queued",false) and not group[1].team_queue_info.is_empty(),true)
	await until(func():return int(group[0].team_queue_info.get("wait_seconds",0))>=10 and int(group[1].team_queue_info.get("wait_seconds",0))>=10,true)
	assert(group[0].team_queue_info.own_radius==150 and group[1].team_queue_info.own_radius==150)
	for i in range(size,size*2):assert(group[i].team_queue_info.is_empty())
	var verified:=group[1].team_queue_info.duplicate()
	group[1].receive({"event":"team_party_queue_status","code":code_b,"size":size,"wait_seconds":9999,"own_radius":600})
	group[1].receive({"event":"team_party_queue_status","code":code_a,"size":size,"wait_seconds":9999,"own_radius":100})
	group[1].receive({"event":"team_party_queue_status","code":code_a,"size":size,"wait_seconds":0,"own_radius":100})
	assert(group[1].team_queue_info==verified)
	assert(group[1].cancel_team_party())
	await until(func():return not group[0].team_party.get("queued",true),true)
	assert(group[0].team_queue_info.is_empty() and group[1].team_queue_info.is_empty())
	if size==2:
		assert(group[0].queue_team_party());await until(func():return group[1].team_party.get("queued",false),true)
		var member:SiegeRankedClient=group[1];var ident:String=member.identity.id
		member.close();await until(func():return server.peer_for(ident)<0,true)
		await until(func():return not group[0].team_party.get("queued",true) and str(group[0].team_party.get("notice","")).contains("disconnected"),true)
		assert(member.reconnect()==OK)
		await until(func():return member.team_party_available and member.team_party.get("code","")==code_a and group[0].team_party.members[1].online,true)

	assert(group[0].queue_team_party() and group[size].queue_team_party())
	await until(func():return group.all(func(c):return not c.team_match_id.is_empty()),true)
	var mid:String=group[0].team_match_id;var team_a:int=int(group[0].team_state.team)
	assert(server.team_matches[mid].parties.size()==2)
	# A modified client must not detach an active seat or split the squad.
	await until(func():return group.all(func(c):return c.team_party.active))
	assert(not group[0].leave_team_party() and group[0].send({"op":"team_party_leave"}))
	await until(func():return group[0].status=="Server: party_match_active",true)
	assert(group[0].team_party.code==code_a and server.party_registry.party_for(group[0].identity.id).accounts.size()==size and server.team_matches[mid].accounts.size()==size*2)
	if size==2:
		var member:SiegeRankedClient=group[1];var ident:String=member.identity.id;var seat:int=int(member.team_state.seat);var previous_tick:int=int(member.team_state.tick)
		member.close();await until(func():return server.peer_for(ident)<0,true)
		await until(func():return int(group[0].team_state.members[seat].offline_ticks)>0,true)
		assert(member.reconnect()==OK)
		await until(func():return member.team_party_available and member.team_match_id==mid and int(member.team_state.seat)==seat and int(member.team_state.tick)>previous_tick and int(member.team_state.members[seat].offline_ticks)==0 and not server.team_matches[mid].offline.has(seat),true)
		assert(member.team_party.code==code_a)

	for i in range(size):
		assert(group[i].team_match_id==mid and int(group[i].team_state.team)==team_a and int(group[size+i].team_state.team)==1-team_a)
		assert(group[i].team_party.active and group[size+i].team_party.active)
	# First party uses lawful placements, second remains empty.
	for cell in [Vector2i(1,3),Vector2i(2,2),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4)]:
		for i in range(size):assert(group[i].team_action("place",{"kind":"spirit","x":cell.x,"y":cell.y}))
		await until(func():return group.all(func(c):return not c.team_pending),true)
	for c in group:assert(c.team_action("ready"))
	for i in range(SiegeRankedDuel.MAX_TICKS+100):
		await pump(true)
		if group.all(func(c):return not c.team_result.is_empty()):break
	assert(group.all(func(c):return not c.team_result.is_empty()))
	for i in range(size):
		assert(int(group[i].team_result.result.winner)==team_a and int(group[i].team_result.delta)==16 and int(group[size+i].team_result.delta)==-16)
	await until(func():return group.all(func(c):return not c.team_party.get("active",true)))
	assert(group[0].team_party.code==code_a and group[1].team_party.code==code_a and group[size].team_party.code==code_b)
	assert(group.all(func(c):return c.profile.rating==1000))
	# Parties survive successful game, but everyone can leave.
	for c in group:assert(c.leave_team_party())
	await until(func():return group.all(func(c):return c.team_party.is_empty()))
	print("PARTY_NETWORK_ACTUAL ",size,"v",size, " intact parties and genuine result")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeRankedServer.new(data,SiegeRankedLadder.new("user://team-party-network.json"));assert(server.start(0)==OK)
	for i in range(8):
		var c:=SiegeRankedClient.new("user://party-network-client-%d.json"%i);clients.append(c);assert(c.connect_local(server.port())==OK)
	await until(func():return clients.all(func(c):return c.connected))
	for i in range(8):assert(clients[i].register_player("Party Player %d"%i))
	await until(func():return clients.all(func(c):return c.authenticated and c.team_party_advertised))
	for c in clients:assert(c.enable_teams())
	await until(func():return clients.all(func(c):return c.team_party_available))
	var four:Array[SiegeRankedClient]=[];four.assign(clients.slice(0,4))
	await party_match(2,four);await party_match(4,clients)
	assert(server.team_ladder.matches.size()==2 and server.ladder.matches.is_empty() and server.party_registry.parties.is_empty())
	for c in clients:c.close()
	server.stop()
	print("NATIVE_TEAM_PARTY_NETWORK PASS real private codes, complete independent 2/4-person squads, member cancellation, no splitting, real 4/8-client victories, retained party and separate ratings")
	quit()
