extends SceneTree
var server:SiegeRankedServer
var lobby:SiegeRankedLobby
var rival:SiegeRankedClient
var scene
func _initialize()->void:call_deferred("run")
func pump(tick:bool=false)->void:
	server.poll_network();lobby.client.poll();rival.poll()
	if tick:server.advance_tick()
	OS.delay_msec(1);await process_frame
func until(check:Callable,tick:bool=false,limit:int=1800)->void:
	for i in range(limit):
		await pump(tick)
		if check.call():return
	assert(false,"Missing native mixed ranked state")
func run()->void:
	scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;scene.set_process(false)
	var original:String=scene.campaign.export_backup()
	scene.show_ranked_lobby();await process_frame;await process_frame
	lobby=scene.ranked_lobby
	assert(not lobby.mixed_queue_button.visible)
	server=SiegeRankedServer.new(scene.catalog,SiegeRankedLadder.new("user://mixed-ui-ladder.json"));assert(server.start(0)==OK)
	lobby.server_port=server.port()
	rival=SiegeRankedClient.new("user://mixed-ui-rival.json")
	lobby.connect_button.pressed.emit();assert(rival.connect_local(server.port())==OK)
	await until(func():return lobby.client.connected and rival.connected)
	lobby.name_field.text="Mixed UI Player";lobby.register_button.pressed.emit();assert(rival.register_player("Mixed UI Rival"))
	await until(func():return lobby.client.ranked_mixed_available and rival.ranked_mixed_available)
	await process_frame
	var mixed:=lobby.mixed_queue_button
	assert(mixed.visible and not mixed.disabled and lobby.queue_button.visible)
	assert(Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(mixed.get_global_rect()) and not mixed.get_global_rect().intersects(lobby.queue_button.get_global_rect()))
	mixed.pressed.emit()
	await until(func():return lobby.client.mixed_requested)
	assert(mixed.disabled and lobby.status_label.text.contains("MIXED ARENAS"))
	lobby.cancel_queue_button.pressed.emit();await until(func():return not lobby.client.mixed_requested)
	assert(not mixed.disabled)
	mixed.pressed.emit();assert(rival.request_queue_mixed())
	await until(func():return lobby.in_match and not rival.match_id.is_empty(),true)
	assert(lobby.client.match_ranked and rival.match_ranked and lobby.client.state.ruleset==SiegeRankedDuel.MOONBRIDGE_RULESET)
	assert(lobby.arena.terrain.background.resource_path.ends_with("ranked-moonbridge-painted.webp"))
	assert(lobby.mobile_pad_targets()==[Vector2i(3,2),Vector2i(4,5),Vector2i(6,3),Vector2i(6,4),Vector2i(7,2)] and lobby.visible_resource_card_count()==4)
	lobby.roster.spirit.pressed.emit()
	for cell in [Vector2i(3,2),Vector2i(4,5),Vector2i(6,3),Vector2i(6,4),Vector2i(7,2)]:
		var before:int=lobby.client.state.towers.size()
		var e:=InputEventScreenTouch.new();e.position=lobby.arena.point(Vector2(cell));e.pressed=true;lobby.arena._gui_input(e)
		await until(func():return not lobby.client.pending and lobby.client.state.towers.size()==before+1,true)
	lobby.ready_button.pressed.emit();assert(rival.action("ready"))
	for i in range(SiegeRankedDuel.MAX_TICKS+100):
		await pump(true)
		if not lobby.in_match:break
	assert(not lobby.in_match and lobby.last_result.outcome=="VICTORY" and lobby.client.profile.rating==1016)
	assert(lobby.last_result.share_text.contains("Moonbridge") and lobby.last_result.share_text.contains("+16 RP (1016 total)") and lobby.last_result.share_text.contains("Waves") and not lobby.last_result.share_text.contains("Mixed UI Rival"))
	assert(lobby.result_copy_button.is_visible_in_tree() and Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(lobby.result_copy_button.get_global_rect()))
	lobby.result_copy_button.pressed.emit();assert(lobby.result_copy_button.text=="COPIED ✓")
	lobby.history_button.pressed.emit();await until(func():return not lobby.client.history.is_empty() and lobby.ladder_rows.get_child_count()>=2)
	assert(lobby.ladder_rows.get_child(1).get_child(0).get_child(2).text=="ARENA • MOONBRIDGE")
	assert(scene.campaign.export_backup()==original)
	rival.close();server.stop();scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_RANKED_MIXED_UI PASS capability-gated native opt-in and cancel, real Moonbridge ranked touch victory +16, genuine history identifies arena, no campaign change")
	quit()
