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
	assert(false,"Missing independent team queue state")
func play(size:int)->void:
	var waiting:=clients[0];var id:=server.peer_for(waiting.identity.id)
	# Isolated trusted fixture: one high-rated player has no eligible
	# opponent in this pool; all other real accounts start at 1000.
	server.team_ladder.modes[str(size)][waiting.identity.id]={"rating":2000,"wins":50,"losses":0,"draws":0}
	assert(waiting.request_team_queue(size))
	await until(func():return server.team_queue.has(id) and not waiting.team_queue_info.is_empty(),true)
	assert(waiting.team_queue_info=={"wait_seconds":0,"own_radius":100})
	var since:int=server.team_queue[id].since
	var low:Array[SiegeRankedClient]=[];low.assign(clients.slice(1,1+size*2))
	for c in low:assert(c.request_team_queue(size))
	await until(func():return low.all(func(c):return not c.team_match_id.is_empty()),true)
	assert(waiting.team_match_id.is_empty() and server.team_queue.has(id) and int(server.team_queue[id].since)==since)
	var mid:=low[0].team_match_id;var seats:Dictionary={}
	for c in low:
		assert(c.team_match_id==mid and int(c.team_profiles[int(c.team_state.seat)].rating)==1000)
		seats[int(c.team_state.seat)]=c
	assert(seats.size()==size*2)
	for cell in [Vector2i(1,3),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4)]:
		for seat in range(size):assert(seats[seat].team_action("place",{"kind":"spirit","x":cell.x,"y":cell.y}))
		await until(func():return low.all(func(c):return not c.team_pending),true)
	for c in low:assert(c.team_action("ready"))
	for i in range(SiegeRankedDuel.MAX_TICKS+100):
		await pump(true)
		if low.all(func(c):return not c.team_result.is_empty()):break
	assert(low.all(func(c):return not c.team_result.is_empty()))
	assert(waiting.team_match_id.is_empty() and int(server.team_queue[id].since)==since and server.team_ladder.profile(size,waiting.identity.id).rating==2000)
	assert(int(waiting.team_queue_info.wait_seconds)>=10 and int(waiting.team_queue_info.own_radius)>100)
	var verified:=waiting.team_queue_info.duplicate()
	waiting.receive({"event":"team_queue_status","size":size,"wait_seconds":0,"own_radius":100})
	waiting.receive({"event":"team_queue_status","size":4 if size==2 else 2,"wait_seconds":99999,"own_radius":600})
	waiting.receive({"event":"team_queue_status","size":size,"wait_seconds":99999,"own_radius":999})
	assert(waiting.team_queue_info==verified)
	for c in low:assert(c.team_queue_info.is_empty())
	assert(waiting.leave_team_queue())
	await until(func():return server.team_queue.is_empty() and waiting.team_queued==0,true)
	assert(waiting.team_queue_info.is_empty())
	print("TEAM_QUEUE_FAIRNESS_ACTUAL ",size,"v",size," compatible group matched and fought; oldest outlier retained its original timestamp; score ",low[0].team_result.result.team_scores)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeRankedServer.new(data,SiegeRankedLadder.new("user://fair-team-base.json"));assert(server.start(0)==OK)
	for i in range(9):
		var c:=SiegeRankedClient.new("user://fair-queue-%d.json"%i);clients.append(c);assert(c.connect_local(server.port())==OK)
	await until(func():return clients.all(func(c):return c.connected))
	for i in range(9):assert(clients[i].register_player("Fair Team %d"%i))
	await until(func():return clients.all(func(c):return c.authenticated and c.team_advertised))
	for c in clients:assert(c.enable_teams())
	await until(func():return clients.all(func(c):return c.team_available))
	await play(2);await play(4)
	assert(server.team_ladder.matches.size()==2 and server.ladder.matches.is_empty())
	for c in clients:assert(c.profile.rating==1000);c.close()
	server.stop()
	print("NATIVE_TEAM_QUEUE_FAIRNESS PASS real separate 2v2 and 4v4 with nine clients, no head-of-line starvation, preserved age and separate rank")
	quit()
