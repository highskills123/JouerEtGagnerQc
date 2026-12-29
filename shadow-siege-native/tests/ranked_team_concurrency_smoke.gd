extends SceneTree
## Actual invite-gated 16-client local capacity: two independent 4v4 matches.
var server:SiegeRankedServer
var clients:Array[SiegeRankedClient]=[]
func _initialize()->void:call_deferred("run")
func poll(tick:bool=false)->void:
	server.poll_network()
	for c in clients:c.poll()
	if tick:server.advance_tick()
func until(check:Callable,tick:bool=false)->void:
	for i in range(4000):
		poll(tick)
		if check.call():return
		OS.delay_msec(1)
	assert(false,"Missing actual concurrent team network state")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var store:=SiegeRankedLadder.new("user://team-load-ladder.json")
	server=SiegeRankedServer.new(data,store)
	var invite:="local-test-invite-only-".repeat(3)
	assert(server.require_beta_invite(invite) and server.start(0)==OK)
	for i in range(SiegeRankedServer.MAX_PEERS):
		var c:=SiegeRankedClient.new("user://team-load-%02d.json"%i);clients.append(c);assert(c.connect_local(server.port())==OK)
	until(func():return clients.all(func(c):return c.connected))
	for i in range(clients.size()):assert(clients[i].send({"op":"register","name":"Team Load %02d"%i,"ruleset":SiegeRankedDuel.RULESET,"invite":invite}))
	until(func():return clients.all(func(c):return c.authenticated and c.team_advertised))
	for c in clients:assert(c.enable_teams())
	until(func():return clients.all(func(c):return c.team_available))
	assert(clients[0].request_team_queue(2) and clients[1].request_team_queue(4))
	until(func():return server.team_queue.size()==2)
	var metrics:=server.private_metrics()
	assert(metrics.team_queued_2==1 and metrics.team_queued_4==1 and metrics.team_matches_4==0)
	assert(clients[0].leave_team_queue() and clients[1].leave_team_queue())
	until(func():return server.team_queue.is_empty())
	assert(clients[0].create_team_party(2))
	until(func():return not clients[0].team_party.is_empty())
	assert(server.private_metrics().parties==1)
	assert(clients[0].leave_team_party())
	until(func():return clients[0].team_party.is_empty())
	for c in clients:assert(c.request_team_queue(4))
	until(func():return clients.all(func(c):return not c.team_match_id.is_empty()),true)
	metrics=server.private_metrics()
	assert(metrics.peers==16 and metrics.matches==0 and metrics.team_matches_4==2 and metrics.team_matches_2==0 and metrics.team_queued_4==0 and metrics.parties==0)
	var seats:Dictionary={}
	for c in clients:
		if not seats.has(c.team_match_id):seats[c.team_match_id]=[]
		seats[c.team_match_id].append(int(c.team_state.seat))
		assert(c.team_state.gold==720 and c.profile.rating==1000 and c.team_state.members.size()==8)
	for group in seats.values():
		group.sort();assert(group==[0,1,2,3,4,5,6,7])
	for cell in [Vector2i(1,3),Vector2i(2,2),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4)]:
		for c in clients:
			if int(c.team_state.team)==0:assert(c.team_action("place",{"kind":"spirit","x":cell.x,"y":cell.y}))
		until(func():return clients.all(func(c):return not c.team_pending),true)
	for c in clients:assert(c.team_action("ready"))
	until(func():return clients.all(func(c):return not c.team_pending),true)
	var samples:Array[int]=[];var saw_projectile:=false
	for i in range(SiegeRankedDuel.MAX_TICKS+100):
		var start:=Time.get_ticks_usec();poll(true)
		if i>=10 and server.team_matches.size()==2:samples.append(Time.get_ticks_usec()-start)
		for c in clients:
			if not c.team_state.get("projectiles",[]).is_empty():saw_projectile=true
		if server.team_matches.is_empty():break
		OS.delay_msec(1)
	until(func():return clients.all(func(c):return c.team_match_id.is_empty() and not c.team_result.is_empty()))
	assert(saw_projectile and server.team_ladder.matches.size()==2 and store.matches.is_empty())
	var ratings:=0
	for c in clients:
		assert(int(c.profile.rating)==1000 and int(c.team_result.result.winner)==0)
		var delta:=16 if int(c.team_result.seat)<4 else -16
		assert(int(c.team_result.delta)==delta and int(c.team_profile.rating)==1000+delta)
		ratings+=int(c.team_profile.rating)
	assert(ratings==16000)
	metrics=server.private_metrics()
	assert(metrics.team_matches_2==0 and metrics.team_matches_4==0 and metrics.team_state_messages>0 and metrics.team_state_messages==metrics.state_messages)
	assert(metrics.team_state_bytes==metrics.state_bytes and metrics.max_team_state_bytes==metrics.max_state_bytes and metrics.max_team_state_bytes<100000)
	assert(metrics.active_ticks>0 and metrics.slow_ticks<=metrics.active_ticks)
	for key in metrics:assert(metrics[key] is int)
	# A fresh store must reload exact persisted team outcomes and solo untouched.
	var reload:=SiegeRankedServer.new(data,SiegeRankedLadder.new("user://team-load-ladder.json"))
	assert(reload.team_ladder.healthy and reload.team_ladder.matches.size()==2 and reload.ladder.matches.is_empty())
	assert(samples.size()>20);samples.sort()
	var p95:=samples[mini(samples.size()-1,ceili(samples.size()*.95)-1)]
	for c in clients:c.close()
	server.stop()
	print("NATIVE_TEAM_CONCURRENCY PASS 16 real invite-gated clients, two simultaneously isolated 4v4 matches, two persisted results, no rating inflation, separate private aggregate metrics. Accelerated local p95 ",p95,"us; team snapshots ",metrics.team_state_messages," / ",metrics.team_state_bytes," bytes, peak ",metrics.max_team_state_bytes,"B")
	quit()
