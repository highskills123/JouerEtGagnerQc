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
	assert(false,"Independent Dawnkeeper network condition absent")
func action(c:SiegeVanguardLabClient,op:String,fields:Dictionary={})->void:
	assert(c.action_vanguard(op,fields));await until(func():return not c.vanguard_pending)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeVanguardLabServer.new(data,SiegeRankedLadder.new("user://support-network-accounts.json"));assert(server.enable_competitive_lab() and server.start(0)==OK)
	for i in range(2):
		var c:=SiegeVanguardLabClient.new("user://support-network-peer-%d.json"%i);clients.append(c);assert(c.connect_local(server.port())==OK)
	await until(func():return clients.all(func(c):return c.connected))
	for i in range(2):assert(clients[i].register_player("Support Network %d"%i))
	await until(func():return clients.all(func(c):return c.authenticated and c.vanguard_advertised))
	for c in clients:assert(c.enable_vanguard())
	await until(func():return clients.all(func(c):return c.vanguard_enabled and c.ranked_lab_enabled))
	for i in range(2):assert(clients[i].queue_vanguard(1,i,"SUPPORT",SiegeVanguardBoard.PORTRAIT_DUEL))
	await until(func():return clients.all(func(c):return not c.vanguard_match_id.is_empty()),true)
	var row:Dictionary=server.vanguard_matches[clients[0].vanguard_match_id]
	var game:SiegeVanguardMatch=row.game
	assert(game.support_roster and clients.all(func(c):return c.vanguard_geometry.support_roster and not c.vanguard_match_ranked))
	for i in range(2):
		var c:=clients[i]
		for pair in ([[6,"bulwark"],[7,"dawnkeeper"],[8,"ranger"],[10,"vanguard"]] if i==0 else [[6,"bulwark"],[8,"ranger"],[10,"arcanist"],[12,"vanguard"]]):
			await action(c,"recruit",{"slot":pair[0],"kind":pair[1]})
		await until(func():return int(c.vanguard_state.vanguard.owned)==4,true)
		await action(c,"ready")
	await until(func():return game.phase=="wave",true)
	var healing_visible:=false;var own_only:=false;var planned:=-1
	for tick in range(16000):
		if game.finished:
			await until(func():return clients.all(func(c):return not c.vanguard_result.is_empty()),true);break
		if game.phase=="build" and game.boards[0].wave>0 and planned!=game.boards[0].wave:
			planned=game.boards[0].wave
			await until(func():return clients.all(func(c):return c.vanguard_state.get("board_phase")=="build" and int(c.vanguard_state.get("wave",-1))==planned),true)
			for c in clients:
				var b:=game.boards[int(c.vanguard_state.team)] as SiegeVanguardBoard
				for slot in [14,16,18,20]:
					if b.fighter_count(0)<8 and b.seat_gold[0]>=100 and b.fighter_in_slot(0,slot).is_empty() and slot in b.formation_slots(0):await action(c,"recruit",{"slot":slot,"kind":"vanguard"})
				await action(c,"ready")
		if clients[0].vanguard_state.get("effects",[]).any(func(e):return e.kind=="vanguard_heal"):
			healing_visible=true
			own_only=clients[1].vanguard_state.get("fighters",[]).all(func(f):return f.kind!="dawnkeeper") and not clients[1].vanguard_state.has("rival_fighters")
		await pump(true)
	assert(game.finished and healing_visible and own_only and int(game.result.healing_casts[0])>0 and int(game.result.healing_casts[1])==0)
	assert(clients.all(func(c):return c.vanguard_result==clients[0].vanguard_result and c.ranking.is_empty()))
	assert(server.competitive_ladder.ledger.is_empty() and server.ladder.matches.is_empty())
	for c in clients:c.close()
	server.stop()
	print("DAWNKEEPER NETWORK PASS actual authenticated private portrait battle, paid healing visible, own-team only, ",game.result," ranked ledger untouched")
	quit()
