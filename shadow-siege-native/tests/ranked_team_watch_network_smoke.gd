extends SceneTree
var server:SiegeRankedServer
var clients:Array[SiegeRankedClient]=[]
var frames:Dictionary={}
var acknowledgements:Dictionary={}
var errors:Dictionary={}
var watch_seen:Dictionary={}
func _initialize()->void:call_deferred("run")
func receive_frame(e:Dictionary,c:SiegeRankedClient)->void:
	match e.get("event"):
		"team_state":
			frames[c]=e
			if e.has("watch_state"):watch_seen[c]=int(watch_seen.get(c,0))+1
		"team_watch_ack":acknowledgements[c]=int(e.target)
		"error":errors[c]=str(e.reason)
func pump(tick:bool=false)->void:
	server.poll_network()
	for c in clients:c.poll()
	if tick:server.advance_tick()
	OS.delay_msec(1);await process_frame
func until(check:Callable,tick:bool=false,limit:int=1800)->void:
	for i in range(limit):
		await pump(tick)
		if check.call():return
	assert(false,"Missing actual ally observation network evidence")
func request(c:SiegeRankedClient,target:Variant)->void:
	acknowledgements.erase(c);errors.erase(c)
	assert(c.send({"op":"team_watch","target":target}))
func watch(c:SiegeRankedClient,target:int)->void:
	acknowledgements.erase(c);errors.erase(c)
	assert(c.request_team_watch(target))
func exercise(size:int,group:Array[SiegeRankedClient])->void:
	frames.clear();acknowledgements.clear();errors.clear();watch_seen.clear()
	for c in group:assert(c.request_team_queue(size,true))
	await until(func():return group.all(func(c):return not c.team_match_id.is_empty()),true)
	var seats:Dictionary={}
	for c in group:seats[int(c.team_state.seat)]=c
	var mid:String=group[0].team_match_id
	var game:SiegeRankedTeamMatch=server.team_matches[mid].game
	var viewer:SiegeRankedClient=seats[0];var ally:SiegeRankedClient=seats[1]
	assert(game.ruleset==SiegeRankedDuel.CLOCKWORK_RULESET)
	assert(viewer.team_state.watch_supported and viewer.team_state.watchable.is_empty())
	assert(not viewer.request_team_watch(1))
	request(viewer,1);await until(func():return errors.get(viewer)=="watch_not_available",true)
	assert(watch_seen.is_empty())
	# Legal independent placements, delaying teammate waves while the viewer
	# genuinely loses with an empty field.
	for seat in range(1,size):
		for row in [[3,2,"frost"],[4,2,"spirit"],[1,1,"spirit"],[6,4,"tide"],[0,4,"spirit"],[4,5,"blade"],[8,1,"prism"]]:
			assert(seats[seat].team_action("place",{"kind":row[2],"x":row[0],"y":row[1]}))
			await until(func():return not seats[seat].team_pending,true)
	assert(viewer.team_action("ready"))
	for i in range(SiegeRankedDuel.MAX_TICKS):
		await pump(true)
		if viewer.team_state.get("phase")=="build" and not viewer.team_pending:viewer.team_action("ready")
		if not viewer.team_state.get("watchable",[]).is_empty():break
	print("WATCH_PHASES ",size," ",game.tick," ",game.board_for(0).phase," ",game.board_for(1).phase," watchable ",viewer.team_state.watchable," ruleset ",game.ruleset)
	assert(game.board_for(0).phase=="lost" and not game.finished and viewer.team_state.watchable.any(func(v):return int(v)==1))
	var own_gold:int=game.board_for(0).gold;var own_seq:=game.next_sequence(0)
	assert(not viewer.request_team_watch(size))
	request(viewer,size)
	await until(func():return errors.get(viewer)=="watch_not_available",true)
	request(viewer,1.5)
	await until(func():return errors.get(viewer)=="watch_not_available",true)
	watch(viewer,1)
	await until(func():return acknowledgements.get(viewer,-2)==1 and frames.get(viewer,{}).has("watch_state") and not viewer.team_watch_state.is_empty(),true)
	var observed:Dictionary=frames[viewer].watch_state
	assert(int(observed.seat)==1 and int(observed.team)==0 and int(observed.gold)==game.board_for(1).gold)
	assert(observed.towers.size()==7 and viewer.team_state.towers.is_empty() and int(viewer.team_state.seat)==0)
	assert(not observed.has("next_seq") and not observed.has("support") and not observed.has("opponent_score") and not observed.has("members"))
	assert(viewer.team_watch_state==observed and viewer.team_watch_target==1 and viewer.team_watch_requested==-2)
	assert(viewer.team_next_seq==own_seq and not viewer.team_action("place",{"kind":"spirit","x":4,"y":2}))
	var bad:=observed.duplicate(true);bad.seat=size
	assert(not viewer.valid_watch_projection(bad))
	bad=observed.duplicate(true);bad.tick=int(observed.tick)-1
	assert(not viewer.valid_watch_projection(bad))
	bad=observed.duplicate(true);bad["next_seq"]=game.next_sequence(1)
	assert(not viewer.valid_watch_projection(bad))
	assert(viewer.drain_sounds().is_empty())

	for c in group:
		if c!=viewer:assert(not frames.get(c,{}).has("watch_state"))
	assert(game.next_sequence(0)==own_seq and game.board_for(0).gold==own_gold)
	var ally_seq:=game.next_sequence(1)
	assert(viewer.send({"op":"team_action","command":{"op":"sell","seq":own_seq,"x":1,"y":3,"seat":1}}))
	await until(func():return not viewer.team_pending,true)
	assert(game.next_sequence(1)==ally_seq and game.board_for(1).towers.size()==7)
	# Capture actual advancing ally board, not a frozen projection.
	var first_tick:=int(observed.tick)
	if ally.team_state.phase=="build":assert(ally.team_action("ready"))
	await until(func():return frames.get(viewer,{}).get("watch_state",{}).get("tick",0)>first_tick and not frames[viewer].watch_state.projectiles.is_empty(),true,2200)
	await until(func():return not viewer.queued_sounds.is_empty(),true,300)
	var heard:=viewer.drain_sounds()
	assert(not heard.is_empty() and viewer.team_watch_sound_id>0)
	var cursor:=viewer.team_watch_sound_id
	viewer.accept_team_watch_frame(viewer.team_watch_state)
	assert(viewer.team_watch_sound_id==cursor and viewer.drain_sounds().is_empty())
	assert(server.team_watch_frames>0 and server.max_team_state_bytes<100000)
	for c in group:
		if c!=viewer:assert(not watch_seen.has(c))
	# A real ally disconnect revokes the observation in the next frame.
	var ally_id:String=ally.identity.id
	ally.close()
	await until(func():return server.peer_for(ally_id)<0 and not frames.get(viewer,{}).has("watch_state"),true)
	assert(not viewer.team_state.watchable.any(func(v):return int(v)==1) and viewer.team_watch_state.is_empty() and viewer.team_watch_target==-1)
	assert(ally.reconnect()==OK)
	await until(func():return ally.team_available and ally.team_match_id==mid and viewer.team_state.watchable.any(func(v):return int(v)==1),true)
	assert(not frames.get(viewer,{}).has("watch_state"))
	for i in range(SiegeRankedServer.TEAM_WATCH_SWITCH_TICKS):await pump(true)
	watch(viewer,1)
	await until(func():return acknowledgements.get(viewer,-2)==1 and frames.get(viewer,{}).has("watch_state") and not viewer.team_watch_state.is_empty(),true)
	if size==4 and viewer.team_state.watchable.any(func(v):return int(v)==2):
		watch(viewer,2)
		await until(func():return errors.get(viewer)=="watch_rate",true)
		for i in range(SiegeRankedServer.TEAM_WATCH_SWITCH_TICKS):await pump(true)
		watch(viewer,2)
		await until(func():return acknowledgements.get(viewer,-2)==2 and int(viewer.team_watch_state.get("seat",-1))==2,true)
	watch(viewer,-1)
	await until(func():return acknowledgements.get(viewer,-2)==-1 and not frames.get(viewer,{}).has("watch_state") and viewer.team_watch_state.is_empty() and viewer.team_watch_target==-1,true)
	assert(int(viewer.team_state.seat)==0 and game.next_sequence(1)>=ally_seq)
	# Finish all genuine boards normally and retain the independent ratings.
	for i in range(SiegeRankedDuel.MAX_TICKS+100):
		await pump(true)
		if group.all(func(c):return not c.team_result.is_empty()):break
		for c in group:
			if c.team_state.get("phase")=="build" and not c.team_pending:c.team_action("ready")
	assert(group.all(func(c):return not c.team_result.is_empty() and c.profile.rating==1000 and c.team_watch_state.is_empty() and c.team_watch_target==-1))
	assert(server.team_matches.is_empty() and server.ladder.matches.is_empty())
	print("TEAM_WATCH_REAL ",size," frames ",server.team_watch_frames," bytes ",server.team_watch_bytes)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeRankedServer.new(data,SiegeRankedLadder.new("user://watch-network-ladder.json"));assert(server.start(0)==OK)
	for i in range(8):
		var c:=SiegeRankedClient.new("user://watch-network-client-%d.json"%i);clients.append(c)
		c.event_received.connect(receive_frame.bind(c));assert(c.connect_local(server.port())==OK)
	await until(func():return clients.all(func(c):return c.connected))
	for i in range(8):assert(clients[i].register_player("Watch Client %d"%i))
	await until(func():return clients.all(func(c):return c.authenticated))
	for c in clients:assert(c.enable_teams())
	await until(func():return clients.all(func(c):return c.team_available))
	var four:Array[SiegeRankedClient]=[];four.assign(clients.slice(0,4))
	await exercise(2,four)
	await exercise(4,clients)
	assert(server.team_ladder.matches.size()==2)
	for c in clients:c.close()
	server.stop()
	print("NATIVE_TEAM_WATCH_NETWORK PASS actual 4/8 authenticated WebSocket players, real elimination, allied live projectiles, explicit read-only start/stop, reject rival/active/fractional targets, no opponent data or action sequence disclosure, strict client validation and separate state, actual persisted team outcomes")
	quit()
