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
	assert(false,"actual Vanguard team network condition absent")
func action(c:SiegeVanguardLabClient,op:String,args:Dictionary={})->void:
	assert(c.action_vanguard(op,args));await until(func():return not c.vanguard_pending)
func play(n:int)->void:
	var group:Array=clients.slice(0,n*2);var code:="FULL%d"%n
	for i in range(n*2):assert(group[i].queue_vanguard(n,0 if i<n else 1,code))
	await until(func():return group.all(func(c):return not c.vanguard_match_id.is_empty()),true)
	var mid:String=group[0].vanguard_match_id;var game:SiegeVanguardMatch=server.vanguard_matches[mid].game
	assert(game.team_size==n and group.all(func(c):return c.vanguard_match_id==mid))
	for i in range(n*2):
		var c:SiegeVanguardLabClient=group[i]
		assert(int(c.vanguard_state.team)==(0 if i<n else 1) and int(c.vanguard_state.seat)==i%n)
		for pair in [[6,"bulwark"],[8,"ranger"],[10,"arcanist"],[12,"vanguard"]]:
			await action(c,"recruit",{"slot":pair[0],"kind":pair[1]})
		await action(c,"worker");await action(c,"ready")
	await until(func():return game.phase=="wave",true)
	var planned:=-1;var send_seen:=false;var result_received:=false
	for tick in range(16000):
		if game.finished:
			await pump(true)
			if group.all(func(c):return not c.vanguard_result.is_empty()):result_received=true;break
		elif game.phase=="build" and int(game.boards[0].wave)>0 and planned!=game.boards[0].wave:
			planned=game.boards[0].wave
			await until(func():return group.all(func(c):return c.vanguard_state.get("board_phase")=="build" and int(c.vanguard_state.get("wave",-1))==planned),true)
			for c in group:
				var side:int=c.vanguard_state.team;var local:int=c.vanguard_state.seat;var b:=game.boards[side] as SiegeVanguardBoard
				if side==0 and local==0 and int(c.vanguard_state.vanguard.embers)>=110:
					await action(c,"send",{"kind":"armor","gate":n-1})
				for slot in [14,16,18,20]:
					if slot in b.formation_slots(local) and b.seat_gold[local]>=100 and b.fighter_count(local)<8 and b.fighter_in_slot(local,slot).is_empty():await action(c,"recruit",{"slot":slot,"kind":"vanguard"})
				await action(c,"ready")
			print("VANGUARD_TEAM_NET_PREP ",n," wave ",planned)
		for enemy in game.boards[1].enemies:
			if enemy.get("tower_wars_sent",false):send_seen=true;assert(int(enemy.lane)==n-1 and enemy.type=="armor")
		await pump(true)
	assert(result_received and game.finished and send_seen and game.result.team_size==n and game.result.team_sent[0]>0 and game.result.fighter_hits[0]>0 and game.result.fighter_hits[1]>0)
	assert(group.all(func(c):return c.vanguard_result==group[0].vanguard_result and c.vanguard_match_id.is_empty()))
	assert(game.result.team_scores[0][0]==6 and game.result.team_scores[1][0]==6)
	print("VANGUARD_NET_COMPLETE ",n," ",game.result)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeVanguardLabServer.new(data,SiegeRankedLadder.new("user://vanguard-team-network-accounts.json"));assert(server.start(0)==OK)
	for i in range(8):
		var c:=SiegeVanguardLabClient.new("user://vanguard-team-peer-%d.json"%i);clients.append(c);assert(c.connect_local(server.port())==OK)
	await until(func():return clients.all(func(c):return c.connected))
	for i in range(8):assert(clients[i].register_player("Vanguard Team %d"%i))
	await until(func():return clients.all(func(c):return c.authenticated and c.vanguard_advertised))
	for c in clients:assert(c.enable_vanguard())
	await until(func():return clients.all(func(c):return c.vanguard_enabled))
	await play(2);await play(4)
	assert(server.ladder.matches.is_empty() and server.team_ladder.matches.is_empty())
	for c in clients:c.close()
	server.stop()
	print("NATIVE_VANGUARD_NETWORK_TEAMS PASS actual four and eight authenticated clients complete real six-wave 2v2/4v4 team matches, paid directed sends and common authoritative result, no ranked changes")
	quit()
