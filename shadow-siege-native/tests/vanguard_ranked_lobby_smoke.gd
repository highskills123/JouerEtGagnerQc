extends SceneTree
var server:SiegeVanguardLabServer
var l:SiegeVanguardNetworkLobby
var rival:SiegeVanguardLabClient
func _initialize()->void:call_deferred("run")
func pump(tick:bool=false)->void:
	server.poll_network();l.client.poll();rival.poll()
	if tick:server.advance_tick()
	OS.delay_msec(1);await process_frame
func until(check:Callable,tick:bool=false,limit:int=1800)->void:
	for i in range(limit):
		await pump(tick)
		if check.call():return
	assert(false,"Vanguard ranked lobby condition missing")
func tap_slot(slot:int)->void:
	var point:Array=l.arena.geometry.routes[int(l.client.vanguard_state.seat)][slot]
	var e:=InputEventScreenTouch.new();e.index=0;e.position=l.arena.point(Vector2(float(point[0]),float(point[1])));e.pressed=true;l.arena._gui_input(e);e.pressed=false;l.arena._gui_input(e)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeVanguardLabServer.new(data,SiegeRankedLadder.new("user://vg-rank-ui-accounts.json"))
	assert(server.enable_competitive_lab() and server.start(0)==OK)
	l=SiegeVanguardNetworkLobby.new();l.setup_network(data,1,server.port(),"user://vg-rank-ui-human.json");root.add_child(l);l.size=Vector2(720,1280);await process_frame
	assert(not l.rank_controls.visible and l.room_field.visible)
	l.connect_button.pressed.emit()
	rival=SiegeVanguardLabClient.new("user://vg-rank-ui-rival.json");assert(rival.connect_local(server.port())==OK)
	await until(func():return l.client.connected and rival.connected)
	l.profile_field.text="Vanguard Ladder";l.register_button.pressed.emit()
	assert(rival.register_player("Vanguard Rival"))
	await until(func():return l.client.ranked_lab_enabled and rival.authenticated and rival.ranked_lab_advertised)
	assert(rival.enable_vanguard());await until(func():return rival.ranked_lab_enabled)
	assert(l.rank_controls.visible and l.room_field.visible)
	l.ranked_toggle.pressed.emit()
	await until(func():return int(l.client.standings.get("size",0))==1)
	assert(l.ranked_choice and not l.room_field.visible and not l.room_team_row.visible and l.rank_caption.text.contains("1000 RP"))
	for size in [2,4,1]:
		l.size_buttons[size].pressed.emit()
		await until(func():return int(l.client.standings.get("size",0))==size)
		assert(l.rank_caption.text.contains("1000 RP") and l.queue_button.text=="FIND RANKED %dv%d"%[size,size])
	l.variant_buttons[SiegeVanguardBoard.PORTRAIT_DUEL].pressed.emit()
	l.ladder_button.pressed.emit();await until(func():return is_instance_valid(l.rank_dialog) and l.rank_dialog.visible)
	assert(l.rank_dialog.dialog_text.contains("No completed ranked matches yet.") and l.rank_dialog.dialog_text.contains("UNRANKED • play your first ranked match") and l.rank_dialog.dialog_text.contains("150 RP TO SILVER"))
	l.rank_dialog.hide()
	await process_frame
	var view:=Rect2(Vector2.ZERO,Vector2(720,1280))
	assert(view.encloses(l.queue_button.get_global_rect()) and view.encloses(l.ladder_button.get_global_rect()))
	l.queue_button.pressed.emit();await until(func():return l.client.queued_ranked)
	assert(rival.queue_ranked_vanguard(1,SiegeVanguardBoard.PORTRAIT_DUEL))
	await until(func():return l.active and not rival.vanguard_match_id.is_empty(),true)
	await process_frame;await process_frame
	var mid:=l.client.vanguard_match_id;var row:Dictionary=server.vanguard_matches[mid]
	var game:SiegeVanguardMatch=row.game
	assert(not l.roster_buttons.has("dawnkeeper") and not l.roster_page_button.visible and not l.arena.geometry.has("support_roster"))
	assert(l.client.vanguard_match_ranked and l.client.vanguard_state.team==0 and l.team_label.text.contains("RANKED LOCAL") and not l.team_label.text.contains("UNRANKED"))
	assert(view.encloses(l.arena.get_global_rect()) and view.encloses(l.ready_button.get_global_rect()) and not l.pause_button.visible and not l.speed_button.visible)
	for pair in [[6,"bulwark"],[8,"ranger"],[10,"arcanist"],[12,"vanguard"]]:
		l.roster_buttons[pair[1]].pressed.emit();tap_slot(pair[0]);l.recruit_button.pressed.emit();await until(func():return not l.client.vanguard_pending)
		for i in range(4):await pump(true)
	l.ready_button.pressed.emit();await until(func():return not l.client.vanguard_pending)
	assert(rival.action_vanguard("ready"));await until(func():return not rival.vanguard_pending)
	await until(func():return game.phase=="wave",true)
	# Actual independent opponent disconnect/reconnect with the same accepted
	# arena, seat and ongoing ranked match. No new queue or duplicate entry.
	var rival_seat:=int(rival.vanguard_state.seat)
	rival.close()
	await until(func():return row.offline.has(1) and rival.ws.get_ready_state()==WebSocketPeer.STATE_CLOSED,true)
	assert(rival.reconnect()==OK)
	await until(func():return rival.ranked_lab_enabled and rival.vanguard_match_id==mid and not row.offline.has(1),true)
	assert(rival.vanguard_match_ranked and rival.vanguard_state.seat==rival_seat and rival.vanguard_geometry.arena_variant==SiegeVanguardBoard.PORTRAIT_DUEL)
	var planned:=0
	for tick in range(16000):
		if game.finished:
			await until(func():return not l.client.vanguard_result.is_empty() and not rival.vanguard_result.is_empty(),true)
			break
		if game.phase=="build" and game.boards[0].wave>planned:
			planned=game.boards[0].wave
			await until(func():return l.client.vanguard_state.get("board_phase")=="build" and rival.vanguard_state.get("board_phase")=="build",true)
			l.ready_button.pressed.emit();await until(func():return not l.client.vanguard_pending)
			assert(rival.action_vanguard("ready"));await until(func():return not rival.vanguard_pending)
		await pump(true)
	assert(game.finished and game.result.winner==0 and l.message_label.text.contains("+16 RP") and l.message_label.text.contains("1016 RP"))
	assert(server.competitive_ladder.ledger.size()==1 and l.client.ranking.recorded and rival.ranking.delta==-16)
	assert(l.debrief_button.visible and not l.debrief_button.disabled and view.encloses(l.debrief_button.get_global_rect()))
	l.debrief_button.pressed.emit();await process_frame
	assert(l.debrief_dialog.visible and l.debrief_dialog.dialog_text.contains("SHADOW SIEGE • VICTORY") and l.debrief_dialog.dialog_text.contains("+16 RP → 1016 RP") and l.debrief_dialog.dialog_text.contains("Waves 2 / 1") and l.debrief_dialog.dialog_text.contains("RANKED LOCAL"))
	assert(l.debrief_copy_button.visible and not l.debrief_dialog.dialog_text.contains(l.client.identity.id))
	l.request_back();assert(not l.debrief_dialog.visible and l.active)
	l.ready_button.pressed.emit();await until(func():return not l.active and l.rank_caption.text.contains("1016 RP"))
	l.ladder_button.pressed.emit();await until(func():return l.rank_dialog.visible)
	assert(l.rank_dialog.dialog_text.contains("POSITION #1 / 2") and l.rank_dialog.dialog_text.contains("WIN STREAK 1") and l.rank_dialog.dialog_text.contains("134 RP TO SILVER"))
	assert(l.rank_dialog.dialog_text.contains("Vanguard Ladder") and l.rank_dialog.dialog_text.contains("1016 RP") and l.rank_dialog.dialog_text.contains("984 RP") and l.rank_dialog.dialog_text.contains("YOUR RECENT MATCHES") and l.rank_dialog.dialog_text.contains("WIN  2–1 waves  +16 RP"))
	l.request_back();assert(not l.rank_dialog.visible and l.client.connected and l.client.authenticated and not l.active)
	l.ranked_toggle.pressed.emit()
	assert(not l.ranked_choice and l.room_field.visible and l.network_caption.text.contains("UNRANKED"))
	rival.close();l.queue_free();await process_frame;server.stop()
	print("VANGUARD_RANKED_LOBBY PASS native touch warrior recruitment, true portrait ranked combat, authenticated reconnect, 1000→1016 RP, separate mode profiles and real ladder dialog")
	quit()
