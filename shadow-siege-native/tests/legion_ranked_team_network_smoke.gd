extends SceneTree
var server:SiegeLegionLabServer
var clients:Array[SiegeLegionLabClient]=[]
func _initialize()->void:call_deferred("run")
func pump(tick:bool=false)->void:
	server.poll_network()
	for c in clients:c.poll()
	if tick:server.advance_tick()
	OS.delay_msec(1);await process_frame
func until(check:Callable,tick:bool=false,limit:int=1600)->void:
	for i in range(limit):
		await pump(tick)
		if check.call():return
	assert(false,"missing actual Legion 4v4 ranked state")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeLegionLabServer.new(data,SiegeRankedLadder.new("user://legion-rank-team-id.json"));assert(server.enable_local_ranked() and server.start(0)==OK)
	for i in range(8):
		var c:=SiegeLegionLabClient.new("user://legion-rank-team-%d.json"%i);clients.append(c);assert(c.connect_local(server.port())==OK)
	await until(func():return clients.all(func(c):return c.connected))
	for i in range(8):assert(clients[i].register_player("Legion Rated Team %d"%i))
	await until(func():return clients.all(func(c):return c.authenticated and c.ranked_advertised))
	for c in clients:assert(c.enable_legion())
	await until(func():return clients.all(func(c):return c.ranked_enabled))
	for c in clients:assert(c.queue_ranked_legion(4,"random"))
	await until(func():return clients.all(func(c):return not c.legion_match_id.is_empty()),true)
	var mid:=clients[0].legion_match_id;var row:Dictionary=server.legion_matches[mid];var m:SiegeLegionMatch=row.game
	assert(m.ranked_eligible and m.round_count==30 and m.team_size==4 and clients.all(func(c):return c.ranked_match and c.legion_match_id==mid))
	for c in clients:
		assert(c.action_legion("recruit",{"slot":10,"kind":c.legion_state.choices[0]}));await until(func():return not c.legion_pending)
		assert(c.action_legion("ready"));await until(func():return not c.legion_pending)
	await until(func():return m.phase=="wave",true)
	var losers:Array=clients.filter(func(c):return int(c.legion_state.team)==1);var winners:Array=clients.filter(func(c):return int(c.legion_state.team)==0)
	assert(winners.size()==4 and losers.size()==4)
	for c in losers:c.close()
	for i in range(SiegeRankedServer.RECONNECT_TICKS+30):
		await pump(true)
		if m.finished:break
	await until(func():return winners.all(func(c):return not c.legion_result.is_empty()),true)
	assert(m.finished and m.winner==0 and winners.all(func(c):return c.ranked_receipt.recorded and int(c.ranked_receipt.delta)==16 and int(c.ranked_receipt.profile.rating)==1016))
	assert(server.legion_ranked_store.ledger.size()==1 and server.ladder.matches.is_empty())
	for c in losers:assert(c.connect_local(server.port())==OK)
	await until(func():return losers.all(func(c):return c.ranked_enabled),true)
	for c in losers:assert(c.request_ranked_status(4,"random"))
	await until(func():return losers.all(func(c):return not c.ranked_status.is_empty()))
	assert(losers.all(func(c):return int(c.ranked_status.profile.rating)==984 and c.ranked_status.history[0].outcome=="abandoned"))
	for c in clients:c.close()
	server.stop()
	print("LEGION_RANKED_TEAM_NETWORK PASS eight real authenticated queued clients, balanced separate Random pool, genuine wave and team forfeit, exact four win/loss rating receipts persisted")
	quit()
