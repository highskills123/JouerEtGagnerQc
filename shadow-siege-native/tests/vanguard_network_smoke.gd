extends SceneTree
var server:SiegeVanguardLabServer
var clients:Array[SiegeVanguardLabClient]=[]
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
	assert(false,"missing actual Vanguard network state")
func action(c:SiegeVanguardLabClient,op:String,args:Dictionary={})->void:
	assert(c.action_vanguard(op,args));await until(func():return not c.vanguard_pending)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeVanguardLabServer.new(data,SiegeRankedLadder.new("user://vanguard-network-accounts.json"));assert(server.start(0)==OK)
	for i in range(8):
		var c:=SiegeVanguardLabClient.new("user://vanguard-peer-%d.json"%i);clients.append(c);assert(c.connect_local(server.port())==OK)
	await until(func():return clients.all(func(c):return c.connected))
	for i in range(8):assert(clients[i].register_player("Vanguard Test %d"%i))
	await until(func():return clients.all(func(c):return c.authenticated and c.vanguard_advertised))
	for c in clients:assert(c.enable_vanguard())
	await until(func():return clients.all(func(c):return c.vanguard_enabled))
	print("VANGUARD_NET_REGISTERED 8")
	assert(clients[0].queue_vanguard(1,0,"DUEL1") and clients[1].queue_vanguard(1,1,"DUEL2"))
	for i in range(10):await pump(true)
	assert(server.vanguard_matches.is_empty())
	assert(clients[1].queue_vanguard(1,1,"DUEL1"))
	await until(func():return not clients[0].vanguard_match_id.is_empty() and not clients[1].vanguard_match_id.is_empty(),true)
	print("VANGUARD_NET_DUEL_STARTED")
	var mid:=clients[0].vanguard_match_id;assert(clients[1].vanguard_match_id==mid)
	var game:SiegeVanguardMatch=server.vanguard_matches[mid].game
	for c in clients.slice(0,2):
		for pair in [[6,"bulwark"],[8,"ranger"],[10,"arcanist"],[12,"vanguard"]]:
			await action(c,"recruit",{"slot":pair[0],"kind":pair[1]})
		await action(c,"worker");await action(c,"ready")
	await until(func():return game.phase=="wave",true)
	print("VANGUARD_NET_DUEL_WAVE1")
	# Reconnect with same local credentials and exact seat while fight continues.
	var reconnecting:=clients[1];reconnecting.close()
	for i in range(20):await pump(true)
	assert(game.phase=="wave" and reconnecting.connect_local(server.port())==OK)
	await until(func():return reconnecting.vanguard_enabled and reconnecting.vanguard_match_id==mid,true)
	assert(int(reconnecting.vanguard_state.team)==1 and int(reconnecting.vanguard_state.seat)==0)
	print("VANGUARD_NET_RECONNECTED")
	var sent:=false;var planned:=-1;var reported_end:=false
	for tick in range(12000):
		if game.finished:
			if not reported_end:
				reported_end=true
				var final_frame:=SiegeVanguardProjection.snapshot(game,0)
				print("VANGUARD_NET_FINAL_MODEL ",game.result," frame ",SiegeVanguardWire.frame(final_frame,SiegeVanguardProjection.geometry(game.boards[0]))," result ",SiegeVanguardWire.result(game.result,final_frame))
				print("VANGUARD_NET_CLIENT_ENDS ",clients[0].vanguard_result," / ",clients[1].vanguard_result)
			await pump(true)
			if not clients[0].vanguard_result.is_empty() and not clients[1].vanguard_result.is_empty():break
		elif game.phase=="build" and int(game.boards[0].wave)>0 and planned!=game.boards[0].wave:
			planned=game.boards[0].wave
			await until(func():return clients.slice(0,2).all(func(c):return c.vanguard_state.get("board_phase")=="build" and int(c.vanguard_state.get("wave",-1))==planned),true)
			print("VANGUARD_NET_DUEL_PREP ",planned)
			for c in clients.slice(0,2):
				if c==clients[0] and int(c.vanguard_state.vanguard.embers)>=110:
					await action(c,"send",{"kind":"armor","gate":0});sent=true
				for slot in [14,16,18,20]:
					var board:=game.boards[int(c.vanguard_state.team)] as SiegeVanguardBoard
					if board.seat_gold[0]>=100 and board.fighter_count(0)<8 and board.fighter_in_slot(0,slot).is_empty():await action(c,"recruit",{"slot":slot,"kind":"vanguard"})
				await action(c,"ready")
		await pump(true)
	assert(game.finished and sent and clients[0].vanguard_result==clients[1].vanguard_result and clients[0].vanguard_result.team_size==1 and server.ladder.matches.is_empty() and server.team_ladder.matches.is_empty())
	# Group 8 actual authenticated peers on two selected teams, then 4
	# clients on a distinct room. Real authoritative starts cannot mix rooms.
	for n in [4,2]:
		var code:="TEAM%d"%n
		for i in range(n*2):assert(clients[i].queue_vanguard(n,0 if i<n else 1,code))
		await until(func():return clients.slice(0,n*2).all(func(c):return not c.vanguard_match_id.is_empty()),true)
		print("VANGUARD_NET_ROOM_STARTED ",n)
		var current:=clients[0].vanguard_match_id;var row:Dictionary=server.vanguard_matches[current];var g:SiegeVanguardMatch=row.game
		assert(g.team_size==n and clients.slice(0,n*2).all(func(c):return c.vanguard_match_id==current))
		for i in range(n*2):
			assert(int(clients[i].vanguard_state.team)==(0 if i<n else 1))
			await action(clients[i],"recruit",{"slot":6,"kind":"bulwark"})
		assert(g.boards[0].fighters.size()==n and g.boards[1].fighters.size()==n)
		# Only room starts and recruitment are under test here. End this
		# fixture through the real, explicitly unranked authoritative
		# interrupted-state outcome, not an unknown synthetic wire reason.
		g.finish("invalid_state",-1);await pump(true)
		await until(func():return clients.slice(0,n*2).all(func(c):return c.vanguard_match_id.is_empty()))
	for c in clients:c.close()
	server.stop()
	print("NATIVE_VANGUARD_NETWORK PASS authenticated independent real 1v1 complete match and reconnect, 2v2/4v4 private room starts and commands, no ranked results")
	quit()
