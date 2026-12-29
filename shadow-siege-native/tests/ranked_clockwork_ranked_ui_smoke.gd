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
	assert(false,"Missing native ranked Clockwork Gauntlet UI state")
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
	server=SiegeRankedServer.new(scene.catalog,SiegeRankedLadder.new("user://clock-rank-ui-ladder.json"));assert(server.start(0)==OK)
	lobby.server_port=server.port();rival=SiegeRankedClient.new("user://clock-rank-ui-rival.json")
	lobby.connect_button.pressed.emit();assert(rival.connect_local(server.port())==OK)
	await until(func():return lobby.client.connected and rival.connected)
	lobby.name_field.text="Clock UI Player";lobby.register_button.pressed.emit();assert(rival.register_player("Clock UI Rival"))
	await until(func():return lobby.client.ranked_clockwork_available and rival.ranked_clockwork_available)
	await process_frame;await process_frame
	var choice:=lobby.clockwork_queue_button
	assert(choice.visible and not choice.disabled)
	var choices:Array=[lobby.queue_button,lobby.mixed_queue_button,choice]
	for i in range(choices.size()):
		assert(choices[i].visible and Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(choices[i].get_global_rect()))
		for j in range(i+1,choices.size()):assert(not choices[i].get_global_rect().intersects(choices[j].get_global_rect()))
	choice.pressed.emit();assert(rival.request_queue_mixed(true,true))
	await until(func():return lobby.in_match and not rival.match_id.is_empty(),true)
	assert(lobby.rival_rank_row.visible)
	assert(lobby.client.match_ranked and lobby.client.state.ruleset==SiegeRankedDuel.CLOCKWORK_RULESET and lobby.resource_values.GOLD.text=="900")
	assert(lobby.arena.terrain.background.resource_path.ends_with("ranked-clockwork-painted.webp") and lobby.mobile_pad_targets().size()==7 and lobby.mobile_tactical_targets().size()==9)
	lobby.move_button.pressed.emit();tap_cell(Vector2i(6,2));await until(func():return not lobby.client.pending and int(lobby.client.state.hero.x)==6 and int(lobby.client.state.hero.y)==2,true)
	for t in [[3,2,"frost"],[4,2,"spirit"],[1,1,"spirit"],[6,4,"tide"],[0,4,"spirit"],[4,5,"blade"],[8,1,"prism"]]:
		await deploy(Vector2i(t[0],t[1]),t[2])
	lobby.ready_button.pressed.emit();assert(rival.action("ready"))
	var prepared:Array[int]=[]
	var grounded:=0
	var seen_charge:=false
	var seen_interrupt:=false
	var seen_forecast:=false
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
		grounded=maxi(grounded,board.chronolocks_broken)
		seen_charge=seen_charge or lobby.wave_forecast.text.contains("/3 GUARDIANS")
		seen_interrupt=seen_interrupt or lobby.wave_forecast.text.contains("TIME LOCK INTERRUPTED!")
		seen_forecast=seen_forecast or lobby.wave_forecast.text.contains("CHRONARCH ×")
		if s.phase=="build" and int(s.wave)>0 and int(s.wave) not in prepared:
			prepared.append(int(s.wave))
			if int(s.wave)==1:
				assert(lobby.wave_forecast.text.contains("SPRITE") and lobby.wave_forecast.text.contains("COG"))
				var font_width:=lobby.wave_forecast.get_theme_font("font").get_string_size(lobby.wave_forecast.text,HORIZONTAL_ALIGNMENT_LEFT,-1,lobby.wave_forecast.get_theme_font_size("font_size")).x
				assert(font_width<=lobby.wave_forecast.size.x and Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(lobby.wave_forecast.get_global_rect()))
				await deploy(Vector2i(3,3),"flame")
			elif int(s.wave)==2:
				await deploy(Vector2i(7,2),"thunder")
				tap_cell(Vector2i(3,2));lobby.upgrade_button.pressed.emit();await until(func():return not lobby.client.pending,true)
			lobby.ready_button.pressed.emit()
		if rival.state.phase=="build" and not rival.pending:rival.action("ready")
	assert(seen_charge and seen_interrupt and seen_forecast)
	assert(final_visual_observed and grounded==2 and not lobby.in_match and lobby.last_result.outcome=="VICTORY")
	await until(func():return rival.match_id.is_empty(),true)
	print("CLOCKWORK RANKED UI RESULT ",lobby.client.profile.rating," ",rival.profile.rating," ",lobby.last_result," ",server.ladder.matches.size())
	assert(lobby.client.profile.rating==1016 and rival.profile.rating==984 and lobby.last_result.share_text.contains("Clockwork Gauntlet") and lobby.last_result.share_text.contains("RANKED") and server.ladder.matches.size()==1)
	var recorded:Dictionary=server.ladder.matches.values()[0]
	var own_tick:int=recorded.result.combat_ticks_a if recorded.a==lobby.client.identity.id else recorded.result.combat_ticks_b
	var rival_tick:int=recorded.result.combat_ticks_b if recorded.a==lobby.client.identity.id else recorded.result.combat_ticks_a
	assert(lobby.last_result.combat_time=={"own":own_tick,"rival":rival_tick})
	assert(lobby.result_time_label.visible and lobby.result_time_label.text.contains("%.1fs"%[float(own_tick)/30.0]) and lobby.last_result.share_text.contains("Active combat"))
	assert(lobby.last_result.perfect_defense and lobby.result_title.text=="VICTORY • PERFECT DEFENSE" and lobby.last_result.share_text.contains("PERFECT DEFENSE • 10/10 shrine"))
	var authentic={"ranked":true,"seat":int(recorded.a!=lobby.client.identity.id),"result":{"winner":recorded.result.winner},"score":recorded.result.duplicate(true)}
	assert(lobby.perfect_ranked_victory(authentic))
	authentic.score.reason="disconnect_forfeit";assert(not lobby.perfect_ranked_victory(authentic))
	authentic.score.reason="score";authentic.ranked=false;assert(not lobby.perfect_ranked_victory(authentic))
	authentic.ranked=true;authentic.result.winner=-1;assert(not lobby.perfect_ranked_victory(authentic))

	assert(lobby.authoritative_combat_time({"seat":0,"score":{}}).is_empty())
	assert(lobby.authoritative_combat_time({"seat":0,"score":{"combat_ticks_a":-1,"combat_ticks_b":12}}).is_empty())
	assert(scene.campaign.export_backup()==original)
	assert(lobby.last_result.pool==4 and lobby.result_replay_button.visible and not lobby.result_replay_button.disabled)
	await process_frame;await process_frame
	assert(Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(lobby.result_replay_button.get_global_rect()) and not lobby.result_replay_button.get_global_rect().intersects(lobby.result_copy_button.get_global_rect()))
	assert(server.clockwork_queue.is_empty()) # no automatic repeat
	lobby.result_replay_button.pressed.emit()
	await until(func():return lobby.client.clockwork_requested)
	var peer:=server.peer_for(lobby.client.identity.id)
	assert(server.clockwork_queue.has(peer) and server.queue.has(peer) and lobby.result_replay_button.disabled and lobby.status_label.text.contains("UP TO 4"))
	lobby.cancel_queue_button.pressed.emit()
	await until(func():return not lobby.client.clockwork_requested)
	assert(server.clockwork_queue.is_empty() and server.queue.is_empty() and lobby.client.profile.rating==1016 and not lobby.result_replay_button.disabled)
	lobby.history_button.pressed.emit();await until(func():return lobby.client.history.has("arena_records"))
	var rec:Dictionary=lobby.client.history.arena_records.rows[0]
	assert(rec.arena=="Clockwork Gauntlet" and rec.wins==1 and rec.losses==0 and rec.draws==0 and rec.rp==16 and rec.perfect_wins==1 and rec.best_perfect_ticks==own_tick)
	assert(lobby.ladder_rows.get_child_count()>=4 and lobby.ladder_rows.get_child(2).text=="YOUR ARENA RECORDS")
	await process_frame;await process_frame
	var jump:Button=lobby.ladder_rows.get_child(0).get_node("ArenaRecordsJump")
	assert(jump.is_visible_in_tree() and jump.get_global_rect().intersects(lobby.ladder_scroll.get_global_rect()))
	jump.pressed.emit();await process_frame;await process_frame
	assert(lobby.ladder_rows.get_child(2).get_global_rect().intersects(lobby.ladder_scroll.get_global_rect()))
	var box=lobby.ladder_rows.get_child(3).get_child(0)
	assert(box.get_child(0).text=="CLOCKWORK GAUNTLET" and box.get_child(1).text=="1W / 0L / 0D • +16 RP" and box.get_child(2).text.contains("best %.1fs"%[float(own_tick)/30.0]))
	var other:Dictionary=server.ladder.personal_arena_records(rival.identity.id).rows[0]
	assert(other.losses==1 and other.rp==-16 and other.perfect_wins==0 and other.best_perfect_ticks==-1)
	rival.close();server.stop();scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_CLOCKWORK_RANKED_UI PASS actual independent opt-in fourth arena, exact painted boss arena, legal touch deployment and two real Chronarch interrupts, +16 RP and no campaign changes")
	quit()
