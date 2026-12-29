extends SceneTree
var server:SiegeRankedServer
var rival:SiegeRankedClient
var lobby:SiegeRankedLobby
var scene
func _initialize()->void:call_deferred("run")
func pump(tick:bool=false)->void:
	server.poll_network();lobby.client.poll();rival.poll()
	if tick:server.advance_tick()
	OS.delay_msec(1);await process_frame
func until(check:Callable,limit:int=1500,tick:bool=false)->void:
	for i in range(limit):
		await pump(tick)
		if check.call():return
	assert(false,"Missing Moonbridge friend UI state")
func run()->void:
	scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;scene.set_process(false)
	var campaign:String=scene.campaign.export_backup()
	scene.show_ranked_lobby();await process_frame;await process_frame
	lobby=scene.ranked_lobby
	server=SiegeRankedServer.new(scene.catalog,SiegeRankedLadder.new("user://moon-friend-ui-ladder.json"));assert(server.start(0)==OK)
	lobby.server_port=server.port()
	rival=SiegeRankedClient.new("user://moon-friend-ui-rival.json")
	lobby.connect_button.pressed.emit();assert(rival.connect_local(server.port())==OK)
	await until(func():return lobby.client.connected and rival.connected)
	lobby.name_field.text="Moon UI Defender";lobby.register_button.pressed.emit();assert(rival.register_player("Moon UI Rival"))
	await until(func():return lobby.client.moonbridge_acknowledged and rival.moonbridge_acknowledged)
	lobby.friend_button.pressed.emit();await process_frame;await process_frame
	var moon:=lobby.friend_moonbridge
	assert(moon.visible and not moon.disabled and lobby.friend_panel.visible and not lobby.practice_row.visible)
	assert(Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(moon.get_global_rect()) and not moon.get_global_rect().intersects(lobby.friend_create.get_global_rect()))
	moon.pressed.emit();await until(func():return not lobby.client.room_code.is_empty())
	assert(lobby.friend_invite_label.text.contains("MOONBRIDGE") and lobby.friend_invite_label.text.contains(lobby.client.room_code) and not moon.visible)
	assert(rival.join_room(lobby.client.room_code));await until(func():return lobby.in_match and not rival.match_id.is_empty(),1500,true)
	assert(not lobby.client.match_ranked and lobby.client.state.ruleset==SiegeRankedDuel.MOONBRIDGE_RULESET)
	var arena:=lobby.arena
	assert(arena.routes[0]==server.matches[rival.match_id].duel.boards[0].path and arena.routes[1]==server.matches[rival.match_id].duel.boards[0].alternate_path and arena.terrain.background.resource_path.ends_with("ranked-moonbridge-painted.webp"))
	assert(lobby.mobile_pad_targets()==[Vector2i(3,2),Vector2i(4,5),Vector2i(6,3),Vector2i(6,4),Vector2i(7,2)] and lobby.visible_resource_card_count()==4)
	lobby.roster.spirit.pressed.emit()
	# Same real touch entry point used on Android; distinct Moonbridge pads.
	for cell in [Vector2i(3,2),Vector2i(4,5),Vector2i(6,3),Vector2i(6,4),Vector2i(7,2)]:
		var before:int=lobby.client.state.towers.size()
		var e:=InputEventScreenTouch.new();e.position=arena.point(Vector2(cell));e.pressed=true;arena._gui_input(e)
		await until(func():return not lobby.client.pending and lobby.client.state.towers.size()==before+1,1500,true)
	lobby.ready_button.pressed.emit();assert(rival.action("ready"))
	var live:=false
	for i in range(SiegeRankedDuel.MAX_TICKS+100):
		await pump(true)
		if not lobby.in_match:break
		if not arena.state.get("projectiles",[]).is_empty():live=true
	assert(live and not lobby.in_match and lobby.last_result.outcome=="VICTORY")
	assert(lobby.client.profile.rating==1000 and rival.profile.rating==1000 and server.ladder.matches.is_empty() and scene.campaign.export_backup()==campaign)
	rival.close();server.stop();scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_MOONBRIDGE_FRIEND_UI PASS native capability-gated create button, room code/map label, real touch deployment and painted map, live projectiles, unranked victory and no save/rating changes")
	quit()
