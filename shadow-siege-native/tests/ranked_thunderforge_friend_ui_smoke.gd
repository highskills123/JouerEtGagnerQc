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
	assert(false,"Missing native Thunderforge friend UI state")
func tap_cell(cell:Vector2i)->void:
	var e:=InputEventScreenTouch.new();e.position=lobby.arena.point(Vector2(cell));e.pressed=true;lobby.arena._gui_input(e)
func deploy(cell:Vector2i,kind:String)->void:
	var count:int=lobby.client.state.towers.size()
	lobby.roster[kind].pressed.emit();tap_cell(cell)
	await until(func():return not lobby.client.pending and lobby.client.state.towers.size()==count+1,true)
func run()->void:
	scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;scene.set_process(false)
	var original:String=scene.campaign.export_backup()
	scene.show_ranked_lobby();await process_frame;await process_frame
	lobby=scene.ranked_lobby
	server=SiegeRankedServer.new(scene.catalog,SiegeRankedLadder.new("user://forge-ui-ladder.json"));assert(server.start(0)==OK)
	lobby.server_port=server.port();rival=SiegeRankedClient.new("user://forge-ui-rival.json")
	lobby.connect_button.pressed.emit();assert(rival.connect_local(server.port())==OK)
	await until(func():return lobby.client.connected and rival.connected)
	lobby.name_field.text="Forge UI Player";lobby.register_button.pressed.emit();assert(rival.register_player("Forge UI Rival"))
	await until(func():return lobby.client.thunderforge_acknowledged and rival.thunderforge_acknowledged)
	lobby.friend_button.pressed.emit();await process_frame;await process_frame
	var forge:=lobby.friend_thunderforge
	assert(forge.visible and not forge.disabled and Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(forge.get_global_rect()) and not forge.get_global_rect().intersects(lobby.friend_moonbridge.get_global_rect()))
	forge.pressed.emit();await until(func():return not lobby.client.room_code.is_empty())
	assert(lobby.friend_invite_label.text.contains("THUNDERFORGE") and not forge.visible)
	assert(rival.join_room(lobby.client.room_code));await until(func():return lobby.in_match and not rival.match_id.is_empty(),true)
	assert(not lobby.rival_rank_row.visible)
	assert(not lobby.client.match_ranked and lobby.client.state.ruleset==SiegeRankedDuel.THUNDERFORGE_RULESET and lobby.resource_values.GOLD.text=="820")
	assert(lobby.arena.terrain.background.resource_path.ends_with("ranked-thunderforge-painted.webp") and lobby.mobile_pad_targets().size()==7 and lobby.mobile_tactical_targets().size()==9)
	lobby.move_button.pressed.emit();tap_cell(Vector2i(8,3));await until(func():return not lobby.client.pending and int(lobby.client.state.hero.x)==8 and int(lobby.client.state.hero.y)==3,true)
	for t in [[3,2,"spirit"],[4,2,"frost"],[7,2,"spirit"],[7,3,"tide"],[4,4,"spirit"],[6,5,"frost"],[8,1,"prism"]]:
		await deploy(Vector2i(t[0],t[1]),t[2])
	lobby.ready_button.pressed.emit();assert(rival.action("ready"))
	var prepared:Array[int]=[]
	var grounded:=0
	var final_visual_observed:=false
	for i in range(SiegeRankedDuel.MAX_TICKS+100):
		await pump(true)
		if not lobby.in_match:break
		if lobby.result_presentation_active:
			assert(lobby.client.match_id.is_empty() and lobby.client.state.finished and lobby.arena.final_visual_active and lobby.ready_button.disabled)
			final_visual_observed=true
			scene.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST);await process_frame
			assert(not lobby.in_match and not is_instance_valid(lobby.leave_dialog) and lobby.last_result.outcome=="VICTORY")
			break
		var s:=lobby.client.state
		var board:SiegeBattle=server.matches[lobby.client.match_id].duel.boards[int(s.seat)]
		grounded=maxi(grounded,board.tempest_grounded)
		if s.phase=="build" and int(s.wave)>0 and int(s.wave) not in prepared:
			prepared.append(int(s.wave))
			if int(s.wave)==1:await deploy(Vector2i(3,4),"flame")
			elif int(s.wave)==2:
				await deploy(Vector2i(9,3),"glacier")
				tap_cell(Vector2i(7,2));lobby.upgrade_button.pressed.emit();await until(func():return not lobby.client.pending,true)
			lobby.ready_button.pressed.emit()
		if rival.state.phase=="build" and not rival.pending:rival.action("ready")
	assert(final_visual_observed and grounded==2 and not lobby.in_match and lobby.last_result.outcome=="VICTORY")
	assert(lobby.client.profile.rating==1000 and rival.profile.rating==1000 and lobby.last_result.share_text.contains("Thunderforge") and lobby.last_result.share_text.contains("UNRANKED") and server.ladder.matches.is_empty())
	assert(scene.campaign.export_backup()==original)
	rival.close();server.stop();scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_THUNDERFORGE_FRIEND_UI PASS actual capability-gated room choice, exact painted boss arena, real screen touch deployment and Tempest grounded twice, genuine win and no RP/save changes")
	quit()
