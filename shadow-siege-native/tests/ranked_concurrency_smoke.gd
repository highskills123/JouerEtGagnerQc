extends SceneTree
## Real bounded local WebSocket load at the configured 16-client beta cap.
var server:SiegeRankedServer
var clients:Array[SiegeRankedClient]=[]
func _initialize()->void:call_deferred("run")
func poll(tick:bool=false)->void:
	server.poll_network()
	for client in clients:client.poll()
	if tick:server.advance_tick()
func all_ready()->bool:
	for c in clients:
		if not c.authenticated:return false
	return true
func all_matched()->bool:
	for c in clients:
		if c.match_id.is_empty():return false
	return true
func until(check:Callable,tick:bool=false)->void:
	for i in range(3000):
		poll(tick)
		if check.call():return
		OS.delay_msec(1)
	assert(false,"Missing actual concurrent WebSocket state")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var store:=SiegeRankedLadder.new("user://concurrency-ladder.json")
	server=SiegeRankedServer.new(data,store);assert(server.start(0)==OK)
	for i in range(SiegeRankedServer.MAX_PEERS):
		var c:=SiegeRankedClient.new("user://concurrency-client-%02d.json"%i)
		clients.append(c);assert(c.connect_local(server.port())==OK)
	until(func():
		for c in clients:
			if not c.connected:return false
		return true)
	for i in range(clients.size()):assert(clients[i].register_player("Duelist %02d"%i))
	until(all_ready)
	for client in clients:assert(client.request_queue())
	until(all_matched,true)
	assert(server.matches.size()==8 and server.peers.size()==16)
	var seats:Dictionary={}
	for c in clients:
		if not seats.has(c.match_id):seats[c.match_id]=[]
		seats[c.match_id].append(int(c.state.seat))
		assert(c.state.gold==720 and c.state.lives==10)
	for match_seats in seats.values():assert(match_seats.size()==2 and match_seats.has(0) and match_seats.has(1))
	# One actual legal placement per side, then true simultaneous combat.
	for c in clients:assert(c.action("place",{"kind":"spirit","x":1,"y":3}))
	until(func():
		for c in clients:
			if c.pending or c.state.towers.size()!=1:return false
		return true,true)
	for c in clients:assert(c.action("ready"))
	until(func():
		for c in clients:
			if c.pending:return false
		return true,true)
	var samples:Array[int]=[]
	var saw_live:=false
	for i in range(SiegeRankedDuel.MAX_TICKS+100):
		var begin:=Time.get_ticks_usec()
		poll(true)
		if i>=10 and server.matches.size()==8:samples.append(Time.get_ticks_usec()-begin)
		for c in clients:
			if not c.state.get("projectiles",[]).is_empty():saw_live=true
		if server.matches.is_empty():break
		OS.delay_msec(1)
	until(func():
		for c in clients:
			if not c.match_id.is_empty():return false
		return true)
	assert(saw_live and store.matches.size()==8 and store.players.size()==16)
	var rating_sum:=0
	for p in store.players.values():
		rating_sum+=int(p.rating);assert(int(p.wins)+int(p.losses)+int(p.draws)==1)
	assert(rating_sum==16*1000)
	var metrics:=server.private_metrics()
	assert(metrics.peers==16 and metrics.matches==0 and metrics.rooms==0 and metrics.queued==0)
	assert(metrics.state_messages>0 and metrics.state_bytes>=metrics.state_messages and metrics.max_state_bytes>0 and metrics.max_state_bytes<131072)
	assert(metrics.active_ticks>0 and metrics.max_tick_us>0 and metrics.slow_ticks<=metrics.active_ticks)
	for key in metrics:assert(metrics[key] is int)
	assert(samples.size()>20);samples.sort()
	var p95:=samples[mini(samples.size()-1,ceili(samples.size()*.95)-1)]
	for c in clients:c.close()
	server.stop()
	print("NATIVE_RANKED_CONCURRENCY PASS 16 actual clients, 8 simultaneous isolated matches, 8 persisted results, no rating inflation; local accelerated p95 poll+tick ",p95,"us; aggregate snapshots ",metrics.state_messages," / ",metrics.state_bytes," bytes; peak ",metrics.max_state_bytes,"B")
	quit()
