extends SceneTree
## Local private lab only. Each seat has a genuine authenticated socket.
var service:SiegeRankedServer
var clients:Array[SiegeRankedClient]=[]
func _initialize()->void:call_deferred("run")
func pump(tick:bool=false)->void:
	service.poll_network()
	for c in clients:c.poll()
	if tick:service.advance_tick()
func until(check:Callable,tick:bool=false)->void:
	for i in range(5000):
		pump(tick)
		if check.call():return
		OS.delay_msec(1)
	assert(false,"Missing actual 32-seat lab state")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var store:=SiegeRankedLadder.new("user://private-32-load.json")
	service=SiegeRankedServer.new(data,store)
	var invite:="isolated-team-capacity-lab-only-".repeat(2)
	assert(service.require_beta_invite(invite) and service.configure_private_peer_limit(32) and service.start(0)==OK)
	for i in range(32):
		var c:=SiegeRankedClient.new("user://lab32-%02d.json"%i);clients.append(c);assert(c.connect_local(service.port())==OK)
	until(func():return clients.all(func(c):return c.connected))
	for i in range(32):
		assert(clients[i].send({"op":"register","name":"Private Lab %02d"%i,"ruleset":SiegeRankedDuel.RULESET,"invite":invite}))
	until(func():return clients.all(func(c):return c.authenticated and c.team_advertised))
	for c in clients:assert(c.enable_teams())
	until(func():return clients.all(func(c):return c.team_available))
	for c in clients:assert(c.request_team_queue(4))
	until(func():return clients.all(func(c):return not c.team_match_id.is_empty()),true)
	assert(service.private_metrics().peer_limit==32 and service.private_metrics().team_matches_4==4)
	var phase_load:Array[int]=[0,0]
	for m in service.team_matches.values():phase_load[int(m.snapshot_phase)]+=int(m.game.team_size)*2
	assert(phase_load==[16,16])
	var seats:Dictionary={}
	for c in clients:
		if not seats.has(c.team_match_id):seats[c.team_match_id]=[]
		seats[c.team_match_id].append(int(c.team_state.seat))
		assert(c.team_state.gold==720 and c.profile.rating==1000 and c.team_state.members.size()==8)
	assert(seats.size()==4)
	for group in seats.values():group.sort();assert(group==[0,1,2,3,4,5,6,7])
	# Quicker genuine tactical encounter than the full high-tier soak:
	# each A seat places three defensive towers; B voluntarily readies.
	for cell in [Vector2i(4,2),Vector2i(4,4),Vector2i(5,3)]:
		for c in clients:
			if int(c.team_state.team)==0:assert(c.team_action("place",{"kind":"spirit","x":cell.x,"y":cell.y}))
		until(func():return clients.all(func(c):return not c.team_pending),true)
	for c in clients:assert(c.team_action("ready"))
	until(func():return clients.all(func(c):return not c.team_pending),true)
	var samples:Array[int]=[];var server_samples:Array[int]=[];var saw_projectile:Dictionary={}
	var prior_ticks:Dictionary={};var periodic_frames:int=0;var max_batch:=0
	var start_all:=Time.get_ticks_msec()
	for i in range(SiegeRankedDuel.MAX_TICKS+100):
		var start:=Time.get_ticks_usec()
		pump()
		var before_messages:int=service.team_state_messages
		var server_start:=Time.get_ticks_usec()
		service.advance_tick()
		max_batch=maxi(max_batch,service.team_state_messages-before_messages)
		var server_elapsed:=Time.get_ticks_usec()-server_start
		if i>10 and service.team_matches.size()==4:
			samples.append(Time.get_ticks_usec()-start);server_samples.append(server_elapsed)
		for c in clients:
			if not c.team_state.get("projectiles",[]).is_empty():saw_projectile[c.team_match_id]=true
			if not c.team_match_id.is_empty():
				var now:=int(c.team_state.tick);var id:=str(c.identity.id)
				var prev:=int(prior_ticks.get(id,-1))
				if prev>=0 and now>prev:
					assert((now-prev)%SiegeRankedServer.SNAPSHOT_EVERY==0);periodic_frames+=1
				prior_ticks[id]=now
		if service.team_matches.is_empty():break
	until(func():return clients.all(func(c):return c.team_match_id.is_empty() and not c.team_result.is_empty()))
	assert(saw_projectile.size()==4 and service.team_ladder.matches.size()==4 and store.matches.is_empty())
	var ratings:=0
	for c in clients:
		assert(c.profile.rating==1000 and c.team_result.result.team_size==4)
		assert(int(c.team_result.result.winner)==0)
		var delta:=16 if int(c.team_result.seat)<4 else -16
		assert(int(c.team_result.delta)==delta and int(c.team_profile.rating)==1000+delta)
		ratings+=int(c.team_profile.rating)
	assert(ratings==32000 and samples.size()>20 and periodic_frames>100 and max_batch<=16)
	var metrics:=service.private_metrics()
	assert(metrics.team_matches_4==0 and metrics.team_state_messages==metrics.state_messages and metrics.team_state_bytes==metrics.state_bytes and metrics.max_team_state_bytes<100000)
	var reopened:=SiegeRankedServer.new(data,SiegeRankedLadder.new("user://private-32-load.json"))
	assert(reopened.team_ladder.healthy and reopened.team_ladder.matches.size()==4 and reopened.ladder.matches.is_empty())
	samples.sort();server_samples.sort()
	var p95:=samples[mini(samples.size()-1,ceili(samples.size()*.95)-1)]
	var server_p95:=server_samples[mini(server_samples.size()-1,ceili(server_samples.size()*.95)-1)]
	print("NATIVE_PRIVATE_32_TEAM_LOAD PASS 32 invite-gated independent clients, four simultaneous actual 4v4 matches, real projectile per match, four persisted outcomes and conserved separate RP. accelerated local wall ",Time.get_ticks_msec()-start_all,"ms; poll+tick p95 ",p95,"us; server advance p95 ",server_p95,"us; slow ticks ",metrics.slow_ticks,"/",metrics.active_ticks,", peak per-tick batch ",max_batch,", snapshots ",metrics.team_state_messages,"/",metrics.team_state_bytes," bytes; peak ",metrics.max_team_state_bytes,"B.")
	for c in clients:c.close()
	service.stop()
	quit()
