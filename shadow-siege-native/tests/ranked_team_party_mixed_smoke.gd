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
	assert(false,"Missing actual mixed team state")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeRankedServer.new(data,SiegeRankedLadder.new("user://mixed-party-base.json"));assert(server.start(0)==OK)
	for i in range(4):
		var c:=SiegeRankedClient.new("user://mixed-party-client-%d.json"%i);clients.append(c);assert(c.connect_local(server.port())==OK)
	await until(func():return clients.all(func(c):return c.connected))
	for i in range(4):assert(clients[i].register_player("Mixed Squad %d"%i))
	await until(func():return clients.all(func(c):return c.authenticated and c.team_mixed_advertised))
	for c in clients:assert(c.enable_teams())
	await until(func():return clients.all(func(c):return c.team_mixed_available))
	assert(clients[0].create_team_party(2) and clients[2].create_team_party(2))
	await until(func():return not clients[0].team_party.is_empty() and not clients[2].team_party.is_empty())
	assert(clients[1].join_team_party(clients[0].team_party.code) and clients[3].join_team_party(clients[2].team_party.code))
	await until(func():return clients.all(func(c):return c.team_party.members.size()==2))
	for i in [0,1,2]:assert(clients[i].set_team_party_mixed(true))
	await until(func():return clients[0].team_party.mixed_ready and clients[2].team_party.mixed_count==1)
	# Raw request bypassing the client-side guard still cannot force a map.
	assert(clients[2].send({"op":"team_party_queue","mixed":true}))
	await until(func():return clients[2].status=="Server: party_not_available",true)
	assert(not clients[2].team_party.queued and server.team_rotation[2]==0)
	assert(clients[3].set_team_party_mixed(true))
	await until(func():return clients.all(func(c):return c.team_party.mixed_ready))
	assert(clients[0].queue_team_party(true) and clients[2].queue_team_party(true))
	await until(func():return clients.all(func(c):return not c.team_match_id.is_empty()),true)
	assert(server.team_rotation[2]==1 and clients.all(func(c):return c.team_state.ruleset==SiegeRankedDuel.CLOCKWORK_RULESET and c.team_state.gold==900))
	assert(server.team_matches[clients[0].team_match_id].parties.size()==2)
	var seats:Dictionary={}
	for c in clients:seats[int(c.team_state.seat)]=c
	for seat in range(2):assert(seats[seat].team_action("move",{"x":6,"y":2}))
	await until(func():return clients.all(func(c):return not c.team_pending),true)
	for row in [[3,2,"frost"],[4,2,"spirit"],[1,1,"spirit"],[6,4,"tide"],[0,4,"spirit"],[4,5,"blade"],[8,1,"prism"]]:
		for seat in range(2):assert(seats[seat].team_action("place",{"x":row[0],"y":row[1],"kind":row[2]}))
		await until(func():return clients.all(func(c):return not c.team_pending),true)
	for c in clients:assert(c.team_action("ready"))
	var prepared:Dictionary={};var seen_boss:=false;var seen_interrupt:=false
	for i in range(SiegeRankedDuel.MAX_TICKS+100):
		await pump(true)
		if clients.all(func(c):return not c.team_result.is_empty()):break
		for seat in range(2):
			var c:SiegeRankedClient=seats[seat]
			var s:Dictionary=c.team_state
			for enemy in s.get("enemies",[]):
				if enemy.kind=="chronarch":
					seen_boss=true
					if enemy.get("chrono_fx",[]).size()==4 and float(enemy.chrono_fx[2])>0:seen_interrupt=true
			if s.phase=="build" and int(s.wave)>0 and not prepared.has("%d:%d"%[seat,int(s.wave)]) and not c.team_pending:
				prepared["%d:%d"%[seat,int(s.wave)]]=true
				if int(s.wave)==1:assert(c.team_action("place",{"x":3,"y":3,"kind":"flame"}))
				elif int(s.wave)==2:assert(c.team_action("place",{"x":7,"y":2,"kind":"thunder"}))
				await until(func():return not c.team_pending,true)
				if int(s.wave)==2:
					assert(c.team_action("upgrade",{"x":3,"y":2}))
					await until(func():return not c.team_pending,true)
				assert(c.team_action("ready"))
		for seat in range(2,4):
			var c:SiegeRankedClient=seats[seat]
			if c.team_state.get("phase")=="build" and not c.team_pending:c.team_action("ready")
	assert(seen_boss and seen_interrupt and clients.all(func(c):return not c.team_result.is_empty()))
	assert(seats[0].team_result.result.winner==0 and seats[0].team_result.result.ruleset==SiegeRankedDuel.CLOCKWORK_RULESET)
	assert(seats[0].team_result.delta==16 and seats[0].profile.rating==1000 and not seats[0].team_result_party_code.is_empty())
	assert(seats[0].team_result.result.team_scores[0]==[6.0,20.0,60.0])
	print("NATIVE_TEAM_PARTY_MIXED PASS server rejected unilateral mixed request, all four invited members opted in, real Clockwork boss interruption and rated victory")
	for c in clients:c.close()
	server.stop();quit()
