extends SceneTree
var server:SiegeVanguardLabServer
var clients:Array[SiegeVanguardLabClient]=[]
var refused:=false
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
	assert(false,"missing actual Foundry Vanguard network state")
func action(c:SiegeVanguardLabClient,op:String,args:Dictionary={})->void:
	assert(c.action_vanguard(op,args));await until(func():return not c.vanguard_pending)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"));var portrait:=SiegeVanguardBoard.FOUNDRY_DUEL
	server=SiegeVanguardLabServer.new(data,SiegeRankedLadder.new("user://foundry-network-accounts.json"));assert(server.enable_competitive_lab() and server.start(0)==OK)
	for i in range(2):
		var c:=SiegeVanguardLabClient.new("user://foundry-network-peer-%d.json"%i);clients.append(c);assert(c.connect_local(server.port())==OK)
	await until(func():return clients.all(func(c):return c.connected))
	for i in range(2):assert(clients[i].register_player("Foundry Duel %d"%i))
	await until(func():return clients.all(func(c):return c.authenticated and c.vanguard_foundry_advertised))
	assert(clients[0].enable_vanguard())
	# Older protocol-compatible client omits the new variant negotiation.
	clients[1].vanguard_opt_in=true
	assert(clients[1].send({"op":"vanguard_support","protocol":SiegeVanguardProjection.PROTOCOL,"ranked_lab":true}))
	await until(func():return clients.all(func(c):return c.vanguard_enabled and c.ranked_lab_enabled))
	assert(clients[0].vanguard_foundry_enabled and not clients[1].vanguard_foundry_enabled)
	assert(not clients[1].queue_vanguard(1,1,"FORGE",portrait))
	assert(not clients[0].queue_ranked_vanguard(1,portrait))
	assert(not clients[0].queue_vanguard(2,0,"FORGE",portrait))
	clients[1].event_received.connect(func(event):if event.get("event")=="error" and event.get("reason")=="vanguard_room_variant":refused=true)
	# Direct new-map packet without negotiated support is refused by the host.
	assert(clients[1].send({"op":"vanguard_queue","size":1,"team":1,"room":"FORGE","arena_variant":portrait}))
	await until(func():return refused,true);assert(server.vanguard_queue.is_empty())
	refused=false
	assert(clients[1].enable_vanguard());await until(func():return clients[1].vanguard_foundry_enabled)
	# A capable host still refuses any raw Foundry ranked queue.
	var rank_refused:Array[bool]=[false]
	clients[0].event_received.connect(func(e):if e.get("event")=="error" and e.get("reason")=="vanguard_ranked_unavailable":rank_refused[0]=true)
	assert(clients[0].send({"op":"vanguard_ranked_queue","size":1,"arena_variant":portrait}))
	await until(func():return rank_refused[0],true);assert(server.competitive_queue.is_empty())
	assert(clients[0].queue_vanguard(1,0,"FORGE",portrait));await until(func():return clients[0].queued_variant==portrait)
	assert(clients[1].queue_vanguard(1,1,"FORGE"))
	await until(func():return refused,true);assert(server.vanguard_matches.is_empty() and clients[1].queued_size==0)
	assert(clients[1].queue_vanguard(1,1,"FORGE",portrait))
	await until(func():return clients.all(func(c):return not c.vanguard_match_id.is_empty()),true)
	var mid:=clients[0].vanguard_match_id;var m:SiegeVanguardMatch=server.vanguard_matches[mid].game
	assert(m.arena_variant==portrait and clients.all(func(c):return c.vanguard_geometry.arena_variant==portrait and c.vanguard_geometry.extent.map(func(v):return int(v))==[15,19] and c.vanguard_geometry.routes[0].size()==47 and c.vanguard_match_id==mid))
	for c in clients:
		for pair in [[6,"bulwark"],[8,"ranger"],[10,"arcanist"],[12,"vanguard"]]:await action(c,"recruit",{"slot":pair[0],"kind":pair[1]})
		await action(c,"worker");await action(c,"ready")
	await until(func():return m.phase=="wave",true)
	var second:=clients[1];second.close()
	for i in range(20):await pump(true)
	assert(second.connect_local(server.port())==OK)
	await until(func():return second.vanguard_enabled and second.vanguard_match_id==mid,true)
	assert(second.vanguard_foundry_enabled and second.vanguard_geometry.arena_variant==portrait and int(second.vanguard_state.team)==1)
	var planned:=-1;var sent:=false
	for tick in range(12000):
		if m.finished:
			await pump(true)
			if clients.all(func(c):return not c.vanguard_result.is_empty()):break
		elif m.phase=="build" and m.boards[0].wave>0 and planned!=m.boards[0].wave:
			planned=m.boards[0].wave
			await until(func():return clients.all(func(c):return c.vanguard_state.board_phase=="build" and int(c.vanguard_state.wave)==planned),true)
			for c in clients:
				if c==clients[0] and int(c.vanguard_state.vanguard.embers)>=110:await action(c,"send",{"kind":"armor","gate":0});sent=true
				var b:=m.boards[int(c.vanguard_state.team)] as SiegeVanguardBoard
				for slot in [14,16,18,20]:
					if b.seat_gold[0]>=100 and b.fighter_count(0)<8 and b.fighter_in_slot(0,slot).is_empty():await action(c,"recruit",{"slot":slot,"kind":"vanguard"})
				await action(c,"ready")
		await pump(true)
	assert(m.finished and sent and clients[0].vanguard_result==clients[1].vanguard_result and clients[0].vanguard_result.arena_variant==portrait and m.score(m.boards[0])[0]==6 and m.score(m.boards[1])[0]==6 and server.ladder.matches.is_empty() and server.competitive_ladder.ledger.is_empty())
	for c in clients:c.close()
	server.stop()
	print("NATIVE_FOUNDRY_NETWORK PASS actual negotiated authenticated 1v1 private room, old capability rejected, raw ranked blocked, mismatched room denied, reconnect same 47-cell map, real six waves and shared result, no RP")
	quit()
