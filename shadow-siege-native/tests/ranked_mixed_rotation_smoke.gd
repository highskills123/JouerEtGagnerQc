extends SceneTree
var server:SiegeRankedServer
var a:SiegeRankedClient
var b:SiegeRankedClient
var legacy:=WebSocketPeer.new()
var legacy_events:Array[Dictionary]=[]
func _initialize()->void:call_deferred("run")
func pump(tick:bool=false)->void:
	server.poll_network();a.poll();b.poll();legacy.poll()
	while legacy.get_available_packet_count()>0:
		var e=JSON.parse_string(legacy.get_packet().get_string_from_utf8())
		if e is Dictionary:legacy_events.append(e)
	if tick:server.advance_tick()
	OS.delay_msec(1)
func until(check:Callable,tick:bool=false,limit:int=2500)->void:
	for i in range(limit):
		pump(tick)
		if check.call():return
	assert(false,"Missing mixed competitive event")
func legacy_event(kind:String)->Dictionary:
	for event in legacy_events:
		if event.get("event")==kind:return event
	return {}
func start_duel(mixed_a:bool,mixed_b:bool,ruleset:String)->void:
	assert(a.request_queue_mixed() if mixed_a else a.request_queue())
	assert(b.request_queue_mixed() if mixed_b else b.request_queue())
	until(func():return not a.match_id.is_empty() and a.match_id==b.match_id,true)
	assert(a.match_ranked and b.match_ranked and a.state.ruleset==ruleset and b.state.ruleset==ruleset)
	assert(a.state.gold==720 and b.state.gold==720 and a.state.lives==10 and b.state.lives==10)
	var duel:SiegeRankedDuel=server.matches[a.match_id].duel
	assert(duel.boards[0].path==duel.boards[1].path and duel.boards[0].alternate_path==duel.boards[1].alternate_path and duel.boards[0].guardian_access==duel.boards[1].guardian_access)
func finish_duel()->void:
	for c in [a,b]:
		assert(c.action("ready"))
		until(func():return not c.pending,true)
	for i in range(SiegeRankedDuel.MAX_TICKS+100):
		pump(true)
		if a.match_id.is_empty() and b.match_id.is_empty():break
	assert(a.match_id.is_empty() and b.match_id.is_empty())
func run()->void:
	var d:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeRankedServer.new(d,SiegeRankedLadder.new("user://mixed-ranked-ladder.json"));assert(server.start(0)==OK)
	a=SiegeRankedClient.new("user://mixed-a.json");b=SiegeRankedClient.new("user://mixed-b.json")
	assert(a.connect_local(server.port())==OK and b.connect_local(server.port())==OK)
	until(func():return a.connected and b.connected)
	assert(a.register_player("Mixed Player A") and b.register_player("Mixed Player B"))
	until(func():return a.ranked_mixed_available and b.ranked_mixed_available)
	start_duel(true,true,SiegeRankedDuel.MOONBRIDGE_RULESET)
	for cell in [Vector2i(3,2),Vector2i(4,5),Vector2i(6,3),Vector2i(6,4),Vector2i(7,2)]:
		assert(a.action("place",{"kind":"spirit","x":cell.x,"y":cell.y}))
		until(func():return not a.pending,true)
	until(func():return a.state.towers.size()==5,true)
	# A V1030 client supports the Moonbridge friend map but not the new
	# ranked pool. Real downgrade authentication must not resume or extend it.
	var mid:=a.match_id;var seat:=int(b.state.seat);var creds:=b.identity.duplicate()
	b.close();until(func():return server.peer_for(creds.id)<0,true)
	var deadline:int=server.matches[mid].offline[seat]
	assert(legacy.connect_to_url("ws://127.0.0.1:%d"%server.port())==OK)
	until(func():return legacy.get_ready_state()==WebSocketPeer.STATE_OPEN,true)
	legacy.send_text(JSON.stringify({"op":"auth","ruleset":SiegeRankedDuel.RULESET,"id":creds.id,"token":creds.token}))
	until(func():return not legacy_event("authenticated").is_empty(),true)
	legacy.send_text(JSON.stringify({"op":"arena_support","ruleset":SiegeRankedDuel.MOONBRIDGE_RULESET}))
	until(func():return not legacy_event("arena_support").is_empty(),true)
	assert(legacy_event("arena_support").ranked_mixed==false and legacy_event("match_start").is_empty() and legacy_event("state").is_empty())
	legacy.send_text(JSON.stringify({"op":"action","command":{"op":"ready","seq":0}}))
	until(func():return legacy_event("error").get("reason")=="arena_update_required",true)
	legacy.close();until(func():return server.peer_for(creds.id)<0,true)
	assert(server.matches[mid].offline[seat]==deadline)
	assert(b.reconnect()==OK);until(func():return b.ranked_mixed_available and b.match_id==mid and not server.matches[mid].offline.has(seat),true)
	finish_duel()
	assert(a.profile.rating==1016 and b.profile.rating==984 and server.mixed_rotation==1)
	assert(a.request_history());until(func():return not a.history.is_empty())
	assert(a.history.rows[0].arena=="Moonbridge" and a.history.rows[0].outcome=="win" and a.history.rows[0].delta==16)
	start_duel(true,true,SiegeRankedDuel.RULESET);finish_duel()
	assert(server.mixed_rotation==2 and server.ladder.matches.size()==2)
	var before:=server.mixed_rotation
	start_duel(true,false,SiegeRankedDuel.RULESET);finish_duel()
	assert(server.mixed_rotation==before and server.ladder.matches.size()==3)
	assert(a.request_history());until(func():return a.history.rows.size()==3)
	assert(a.history.rows[0].arena=="Sakura Crossroads" and a.history.rows[1].arena=="Sakura Crossroads" and a.history.rows[2].arena=="Moonbridge")
	assert(int(a.profile.rating)+int(b.profile.rating)==2000)
	a.close();b.close();server.stop()
	print("NATIVE_RANKED_MIXED_ROTATION PASS actual opt-in competitive Moonbridge victory +16, fair same boards, next Sakura, mixed/default fallback Sakura, downgrade-safe reconnect, authoritative persistent map history and zero-sum ratings")
	quit()
