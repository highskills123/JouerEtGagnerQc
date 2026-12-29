extends SceneTree
var server:SiegeRankedServer
var rival:SiegeRankedClient
var scene
var lobby:SiegeRankedLobby
func _initialize()->void:call_deferred("run")
func pump(tick:bool=false)->void:
	server.poll_network();lobby.client.poll();rival.poll()
	if tick:server.advance_tick()
	OS.delay_msec(1);await process_frame
func until(check:Callable,limit:int=1500,tick:bool=false)->void:
	for i in range(limit):
		await pump(tick)
		if check.call():return
	assert(false,"Missing friend UI state")
func run()->void:
	scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;scene.set_process(false)
	var original:String=scene.campaign.export_backup()
	scene.show_mode_menu();await process_frame;await process_frame
	var entry:Button
	for child in scene.root_box.get_children():
		if child is Button and "RANKED PVP" in child.text:entry=child
	assert(is_instance_valid(entry));entry.pressed.emit();await process_frame;await process_frame
	lobby=scene.ranked_lobby
	server=SiegeRankedServer.new(scene.catalog,SiegeRankedLadder.new("user://friend-ui-ladder.json"));assert(server.start(0)==OK)
	lobby.server_port=server.port()
	rival=SiegeRankedClient.new("user://friend-ui-rival.json")
	lobby.connect_button.pressed.emit();assert(rival.connect_local(server.port())==OK)
	await until(func():return lobby.client.connected and rival.connected)
	lobby.name_field.text="Friend UI";lobby.register_button.pressed.emit();assert(rival.register_player("Friend Rival"))
	await until(func():return lobby.client.authenticated and rival.authenticated)
	assert(lobby.friend_button.visible and not lobby.friend_panel.visible)
	lobby.friend_button.pressed.emit();await process_frame;await process_frame
	assert(lobby.friend_panel.visible and not lobby.queue_button.visible and not lobby.ladder_button.visible)
	assert(Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(lobby.friend_create.get_global_rect()) and Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(lobby.friend_join.get_global_rect()))
	lobby.friend_create.pressed.emit();await until(func():return lobby.client.room_code.length()==12)
	var first_code:=lobby.client.room_code
	assert(lobby.friend_invite_label.text.contains(first_code) and lobby.friend_cancel.visible and not lobby.friend_join.visible)
	lobby.friend_cancel.pressed.emit();await until(func():return lobby.client.room_code.is_empty())
	assert(lobby.friend_join.visible)
	lobby.friend_code_field.text="ABCDEF123456";lobby.friend_code_field.grab_focus();await process_frame
	scene.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST);await process_frame
	assert(lobby.friend_panel.visible and lobby.friend_code_field.text=="ABCDEF123456" and not lobby.friend_code_field.has_focus())
	assert(rival.create_room());await until(func():return rival.room_code.length()==12)
	lobby.friend_code_field.text=rival.room_code.to_lower()
	lobby.friend_join.pressed.emit();await until(func():return lobby.in_match and not rival.match_id.is_empty(),1500,true)
	assert(not lobby.client.match_ranked and not rival.match_ranked)
	var arena:=lobby.arena;assert(arena.size.x>500)
	lobby.roster.spirit.pressed.emit()
	for cell in [Vector2i(1,3),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4)]:
		var before:=int(lobby.client.state.towers.size())
		var e:=InputEventScreenTouch.new();e.position=arena.point(Vector2(cell));e.pressed=true;arena._gui_input(e)
		await until(func():return not lobby.client.pending and lobby.client.state.towers.size()==before+1,1500,true)
	lobby.ready_button.pressed.emit();assert(rival.action("ready"))
	var live:=false
	for i in range(SiegeRankedDuel.MAX_TICKS+100):
		await pump(true)
		if not lobby.in_match:break
		if not arena.state.get("projectiles",[]).is_empty():live=true
	assert(live and not lobby.in_match and lobby.last_result.result_text.contains("VICTORY") and lobby.last_result.result_text.contains("UNRANKED") and lobby.last_result.result_text.contains("no RP"))
	assert(lobby.client.profile.rating==1000 and rival.profile.rating==1000 and lobby.client.profile.wins==0 and scene.campaign.export_backup()==original)
	assert(server.ladder.matches.is_empty())
	assert(lobby.lobby_art.texture.resource_path.ends_with("pvp-victory-painted.webp"))
	assert(lobby.result_score_values.size()==3 and lobby.last_result.scores.has("own") and lobby.last_result.scores.has("rival"))
	assert(lobby.result_panel.visible and lobby.result_title.text=="VICTORY" and lobby.result_detail.text.contains("UNRANKED") and lobby.result_detail.text.contains("no RP change"))
	assert(lobby.last_result.share_text.contains("Sakura Crossroads") and lobby.last_result.share_text.contains("UNRANKED • No RP change") and not lobby.last_result.share_text.contains("Friend Rival") and not lobby.last_result.share_text.contains("1000"))
	assert(lobby.result_copy_button.visible);lobby.result_copy_button.pressed.emit();assert(lobby.result_copy_button.text=="COPIED ✓")
	lobby.history_button.pressed.emit()
	await until(func():return lobby.client.history.has("rows") and lobby.history_open)
	await process_frame;await process_frame
	assert(lobby.client.history.rows.is_empty() and not lobby.client.history.has("arena_records") and lobby.visible_empty_history())
	assert(lobby.ladder_rows.get_child(0).get_node_or_null("ArenaRecordsJump")==null)
	lobby.show_history({"rows":[],"legacy_count":0,"arena_records":{}})
	await process_frame;await process_frame
	assert(lobby.visible_empty_history())

	rival.close();server.stop();scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_FRIEND_UI PASS safe room creation/cancel, valid viewport, keyboard Back, real touch join/control, unranked victory and no ladder/campaign change")
	quit()
