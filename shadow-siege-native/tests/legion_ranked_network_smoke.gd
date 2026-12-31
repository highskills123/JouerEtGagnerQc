extends SceneTree
var server:SiegeLegionLabServer
var clients:Array[SiegeLegionLabClient]=[]
var errors:Array[String]=[]
func _initialize()->void:call_deferred("run")
func pump(tick:bool=false)->void:
	server.poll_network()
	for c in clients:c.poll()
	if tick:server.advance_tick()
	OS.delay_msec(1);await process_frame
func until(check:Callable,tick:bool=false,limit:int=1500)->void:
	for i in range(limit):
		await pump(tick)
		if check.call():return
	assert(false,"missing actual Legion ranked state")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeLegionLabServer.new(data,SiegeRankedLadder.new("user://legion-rank-net-id.json"));assert(server.enable_local_ranked() and server.start(0)==OK)
	for i in range(2):
		var c:=SiegeLegionLabClient.new("user://legion-rank-net-%d.json"%i);clients.append(c);assert(c.connect_local(server.port())==OK)
		c.event_received.connect(func(e):if e.get("event")=="error":errors.append(str(e.reason)))
	await until(func():return clients.all(func(c):return c.connected))
	for i in range(2):assert(clients[i].register_player("Legion Rated %d"%i))
	await until(func():return clients.all(func(c):return c.authenticated and c.ranked_advertised))
	# A valid authenticated old client can't send ranked packets without capability negotiation.
	clients[1].ranked_advertised=false
	for c in clients:assert(c.enable_legion())
	await until(func():return clients.all(func(c):return c.enabled))
	assert(clients[0].ranked_enabled and not clients[1].ranked_enabled)
	assert(clients[1].send({"op":"legion_ranked_queue","size":1,"policy":"free"}))
	await until(func():return "legion_ranked_unavailable" in errors)
	clients[1].ranked_advertised=true;assert(clients[1].enable_legion())
	await until(func():return clients[1].ranked_enabled)
	assert(clients[0].request_ranked_status(1,"free"));await until(func():return not clients[0].ranked_status.is_empty())
	assert(int(clients[0].ranked_status.profile.rating)==1000)
	for c in clients:assert(c.queue_ranked_legion(1,"free"))
	await until(func():return clients.all(func(c):return not c.legion_match_id.is_empty()),true)
	var mid:=clients[0].legion_match_id;var m:SiegeLegionMatch=server.legion_matches[mid].game
	assert(m.ranked_eligible and m.round_count==30 and m.team_size==1 and clients.all(func(c):return c.ranked_match))
	for c in clients:
		assert(c.action_legion("recruit",{"slot":10,"kind":"vanguard"}));await until(func():return not c.legion_pending)
		assert(c.action_legion("ready"));await until(func():return not c.legion_pending)
	await until(func():return m.phase=="wave",true)
	var victim:SiegeLegionLabClient=clients.filter(func(c):return int(c.legion_state.team)==1)[0]
	var winner:SiegeLegionLabClient=clients.filter(func(c):return int(c.legion_state.team)==0)[0]
	victim.close()
	for i in range(SiegeRankedServer.RECONNECT_TICKS+30):
		await pump(true)
		if m.finished:break
	await until(func():return not winner.legion_result.is_empty(),true)
	assert(m.finished and m.winner==0 and winner.ranked_receipt.recorded and int(winner.ranked_receipt.delta)==16 and int(winner.ranked_receipt.profile.rating)==1016)
	assert(server.legion_ranked_store.ledger.size()==1 and server.ladder.matches.is_empty())
	assert(victim.connect_local(server.port())==OK)
	await until(func():return victim.enabled and victim.ranked_enabled,true)
	assert(victim.request_ranked_status(1,"free"));await until(func():return not victim.ranked_status.is_empty())
	assert(int(victim.ranked_status.profile.rating)==984 and victim.ranked_status.history[0].outcome=="abandoned")
	assert(winner.request_ranked_status(4,"free"));await until(func():return int(winner.ranked_status.size)==4)
	assert(int(winner.ranked_status.profile.rating)==1000)
	for c in clients:c.close()
	server.stop()
	print("LEGION_RANKED_NETWORK PASS explicitly enabled local ladder, two authenticated queued accounts, genuine full-length match starts, real disconnect forfeit and durable separate rank receipt/reload history")
	quit()
