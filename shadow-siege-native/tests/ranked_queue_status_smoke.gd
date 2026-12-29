extends SceneTree
var server:SiegeRankedServer
var lobby:SiegeRankedLobby
var old:=WebSocketPeer.new()
var events:Array[Dictionary]=[]
func _initialize()->void:call_deferred("run")
func pump(tick:bool=false)->void:
	server.poll_network();lobby.client.poll();old.poll()
	while old.get_available_packet_count()>0:
		var e=JSON.parse_string(old.get_packet().get_string_from_utf8())
		if e is Dictionary:events.append(e)
	if tick:server.advance_tick()
	OS.delay_msec(1);await process_frame
func until(check:Callable,tick:bool=false,limit:int=1000)->void:
	for i in range(limit):
		await pump(tick)
		if check.call():return
	assert(false,"Missing actual queue telemetry or network state")
func event(kind:String)->Dictionary:
	for e in events:
		if e.get("event")==kind:return e
	return {}
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;scene.set_process(false)
	scene.visual_quality="balanced";scene.show_ranked_lobby();await process_frame;await process_frame
	lobby=scene.ranked_lobby
	var ladder:=SiegeRankedLadder.new("user://queue-status-test.json")
	server=SiegeRankedServer.new(scene.catalog,ladder);assert(server.start(0)==OK)
	lobby.server_port=server.port();lobby.connect_button.pressed.emit();assert(old.connect_to_url("ws://127.0.0.1:%d"%server.port())==OK)
	await until(func():return lobby.client.connected and old.get_ready_state()==WebSocketPeer.STATE_OPEN)
	lobby.name_field.text="Queue Alpha";lobby.register_button.pressed.emit()
	old.send_text(JSON.stringify({"op":"register","name":"Queue Legacy","ruleset":SiegeRankedDuel.RULESET}))
	await until(func():return lobby.client.queue_status_available and not event("registered").is_empty())
	var old_id:String=event("registered").id
	ladder.players[old_id].rating=1150 # Isolated rating fixture; real server queue matching uses it.
	old.send_text(JSON.stringify({"op":"queue"}))
	await until(func():return not event("queued").is_empty())
	for i in range(65):await pump(true)
	assert(event("queue_status").is_empty() and server.queue.size()==1)
	old.send_text(JSON.stringify({"op":"leave_queue"}));await until(func():return not event("queue_left").is_empty())
	lobby.queue_button.pressed.emit()
	await until(func():return not lobby.client.queue_info.is_empty())
	assert(lobby.client.queue_info=={"wait_seconds":0,"own_radius":100} and lobby.status_label.text.contains("YOUR WINDOW ±100 RP"))
	for i in range(300):await pump(true)
	await until(func():return int(lobby.client.queue_info.wait_seconds)>=10,true)
	assert(lobby.client.queue_info.own_radius==150 and lobby.status_label.text.contains("YOUR WINDOW ±150 RP") and not lobby.in_match)
	assert(SiegeRankedServer.search_radius(0)==100 and SiegeRankedServer.search_radius(299)==100 and SiegeRankedServer.search_radius(300)==150 and SiegeRankedServer.search_radius(99999)==600)
	lobby.cancel_queue_button.pressed.emit();await until(func():return lobby.client.status=="Queue cancelled")
	assert(lobby.client.queue_info.is_empty() and not lobby.status_label.text.contains("YOUR WINDOW"))
	lobby.queue_button.pressed.emit();await until(func():return not lobby.client.queue_info.is_empty())
	assert(lobby.client.queue_info.wait_seconds==0 and lobby.client.queue_info.own_radius==100)
	for i in range(305):await pump(true)
	await until(func():return lobby.client.queue_info.own_radius==150,true)
	old.send_text(JSON.stringify({"op":"queue"}))
	await until(func():return lobby.in_match and not event("match_start").is_empty(),true)
	assert(lobby.client.queue_info.is_empty() and lobby.client.opponent_profile.rating==1150 and event("queue_status").is_empty())
	assert(lobby.client.match_ranked and lobby.client.state.ruleset==SiegeRankedDuel.RULESET and server.queue.is_empty())
	assert(lobby.arena.visual_quality=="balanced" and not lobby.arena.cinematic_fx())
	old.close();lobby.client.close();server.stop();scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_RANKED_QUEUE_STATUS PASS real server tick wait and expanding window, native visible actual status, cancel/restart clears, legacy receives none, real 150-RP eligible match after expansion")
	quit()
