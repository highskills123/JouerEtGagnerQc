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
	assert(false,"Missing native expanded ranked Forge UI state")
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
	server=SiegeRankedServer.new(scene.catalog,SiegeRankedLadder.new("user://forge-ranked-ui-ladder.json"));assert(server.start(0)==OK)
	lobby.server_port=server.port();rival=SiegeRankedClient.new("user://forge-ranked-ui-rival.json")
	lobby.connect_button.pressed.emit();assert(rival.connect_local(server.port())==OK)
	await until(func():return lobby.client.connected and rival.connected)
	lobby.name_field.text="Forge UI Player";lobby.register_button.pressed.emit();assert(rival.register_player("Forge UI Rival"))
	await until(func():return lobby.client.ranked_forge_available and rival.ranked_forge_available)
	await process_frame
	var forge:=lobby.mixed_queue_button
	assert(forge.visible and not forge.disabled and forge.text=="MIXED • 3 ARENAS" and Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(forge.get_global_rect()))
	forge.pressed.emit();await until(func():return lobby.client.forge_requested)
	assert(lobby.status_label.text.contains("UP TO 3"))
	assert(rival.request_queue_mixed(true));await until(func():return lobby.in_match and not rival.match_id.is_empty(),true)
	assert(lobby.client.match_ranked and lobby.client.state.ruleset==SiegeRankedDuel.THUNDERFORGE_RULESET and lobby.resource_values.GOLD.text=="820")
	assert(lobby.arena.terrain.background.resource_path.ends_with("ranked-thunderforge-painted.webp") and lobby.mobile_pad_targets().size()==7 and lobby.mobile_tactical_targets().size()==9)
	assert(lobby.arena.build_pads.has(Vector2i(3,2)) and lobby.action_summary.text.contains("gold socket"))
	lobby.move_button.pressed.emit();assert(lobby.arena.build_pads.is_empty());tap_cell(Vector2i(8,3));await until(func():return not lobby.client.pending and int(lobby.client.state.hero.x)==8 and int(lobby.client.state.hero.y)==3,true)
	assert(lobby.arena.build_pads.has(Vector2i(3,2)))
	for t in [[3,2,"spirit"],[4,2,"frost"],[7,2,"spirit"],[7,3,"tide"],[4,4,"spirit"],[6,5,"frost"],[8,1,"prism"]]:
		await deploy(Vector2i(t[0],t[1]),t[2])
		assert(lobby.arena.build_pads.is_empty())
	lobby.ready_button.pressed.emit();assert(rival.action("ready"))
	var prepared:Array[int]=[]
	var grounded:=0
	var final_visual_observed:=false
	var observed_grounded_hud:=false
	var observed_boss_forecast:=false
	for i in range(SiegeRankedDuel.MAX_TICKS+100):
		await pump(true)
		if not lobby.in_match:break
		if lobby.result_presentation_active:
			assert(lobby.client.match_id.is_empty() and lobby.client.state.finished and lobby.arena.final_visual_active and lobby.ready_button.disabled)
			final_visual_observed=true
			continue
		var s:=lobby.client.state
		var board:SiegeBattle=server.matches[lobby.client.match_id].duel.boards[int(s.seat)]
		grounded=maxi(grounded,board.tempest_grounded)
		for e in s.enemies:
			if e.kind!="tempest":continue
			var fx:Array=e.get("tempest_fx",[])
			if fx.size()==3 and float(fx[2])>0.0:
				assert(lobby.wave_forecast.text.contains("TEMPEST GROUNDED"))
				observed_grounded_hud=true
		if s.phase=="build" and int(s.wave)>0 and int(s.wave) not in prepared:
			prepared.append(int(s.wave))
			if int(s.wave)==1:await deploy(Vector2i(3,4),"flame")
			elif int(s.wave)==2:
				assert(lobby.wave_forecast.text.contains("TEMPEST ×1") and lobby.wave_forecast.text.contains("SLOW/FREEZE"))
				assert(lobby.wave_forecast.tooltip_text.contains("Tempest King") and lobby.wave_forecast.tooltip_text.contains("charge or dash"))
				observed_boss_forecast=true
				await deploy(Vector2i(9,3),"glacier")
				tap_cell(Vector2i(7,2));lobby.upgrade_button.pressed.emit();await until(func():return not lobby.client.pending,true)
			lobby.ready_button.pressed.emit()
		if rival.state.phase=="build" and not rival.pending:rival.action("ready")
	assert(observed_grounded_hud and observed_boss_forecast)
	assert(final_visual_observed and grounded==2 and not lobby.in_match and lobby.last_result.outcome=="VICTORY")
	await until(func():return rival.match_id.is_empty() and lobby.client.profile.rating==1016)
	assert(lobby.lobby_art.texture.resource_path.ends_with("pvp-victory-painted.webp") and lobby.lobby_art.texture.get_size()==Vector2(2172,724))
	assert(lobby.result_score_values.size()==3 and lobby.last_result.scores.own==[3,10,30] and lobby.result_score_values.SHRINE.text.begins_with("10 – ") and lobby.result_score_values.KOs.text.begins_with("30 – "))
	await process_frame;await process_frame
	assert(Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(lobby.result_score_row.get_global_rect()) and lobby.result_score_row.size.y<64)
	assert(Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(lobby.result_panel.get_global_rect()))
	assert(lobby.client.profile.rating==1016 and rival.profile.rating==984 and lobby.last_result.share_text.contains("Thunderforge") and lobby.last_result.share_text.contains("+16 RP") and server.ladder.matches.size()==1)
	lobby.history_button.pressed.emit();await until(func():return not lobby.client.history.is_empty() and lobby.ladder_rows.get_child_count()>=2)
	assert(lobby.ladder_rows.get_child(1).get_child(0).get_child(2).text=="ARENA • THUNDERFORGE")
	var actual:Dictionary=lobby.client.history.rows[0]
	for i in range(3):assert(int(lobby.last_result.scores.own[i])==int(actual.own_score[i]) and int(lobby.last_result.scores.rival[i])==int(actual.opponent_score[i]))
	assert(scene.campaign.export_backup()==original)
	rival.close();server.stop();scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_FORGE_RANKED_UI PASS actual three-arena opt-in control, exact painted boss arena, real screen touch deployment and two groundings, genuine +16 RP and recorded Thunderforge history")
	quit()
