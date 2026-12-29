extends SceneTree
var server:SiegeRankedServer
var scene
var lobby:SiegeRankedLobby
var rivals:Array[SiegeRankedClient]=[]
func _initialize()->void:call_deferred("run")
func pump(tick:bool=false)->void:
	server.poll_network();lobby.client.poll()
	for c in rivals:c.poll()
	if tick:server.advance_tick()
	OS.delay_msec(1);await process_frame
func until(check:Callable,tick:bool=false,limit:int=1800)->void:
	for i in range(limit):
		await pump(tick)
		if check.call():return
	assert(false,"Missing actual mixed team UI state")
func tap(cell:Vector2i)->void:
	var e:=InputEventScreenTouch.new();e.pressed=true;e.position=lobby.arena.point(Vector2(cell));lobby.arena._gui_input(e)
func run()->void:
	scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;scene.set_process(false)
	var original:String=scene.campaign.export_backup()
	scene.show_ranked_lobby();await process_frame;await process_frame;lobby=scene.ranked_lobby
	server=SiegeRankedServer.new(scene.catalog,SiegeRankedLadder.new("user://mixed-team-ui-base.json"));assert(server.start(0)==OK);lobby.server_port=server.port();lobby.connect_button.pressed.emit()
	for i in range(3):
		var c:=SiegeRankedClient.new("user://mixed-team-ui-other-%d.json"%i);rivals.append(c);assert(c.connect_local(server.port())==OK)
	await until(func():return lobby.client.connected and rivals.all(func(c):return c.connected))
	lobby.name_field.text="Mixed UI Player";lobby.register_button.pressed.emit()
	for i in range(3):assert(rivals[i].register_player("Mixed UI Rival %d"%i))
	await until(func():return lobby.client.authenticated and lobby.client.team_mixed_advertised and rivals.all(func(c):return c.authenticated and c.team_mixed_advertised))
	for c in rivals:assert(c.enable_teams())
	await until(func():return rivals.all(func(c):return c.team_mixed_available))
	lobby.team_button.pressed.emit()
	await until(func():return lobby.client.team_mixed_available and lobby.team_screen)
	assert(lobby.team_mixed_button.visible and lobby.team_mixed_button.text=="SAKURA ONLY")
	lobby.team_mixed_button.pressed.emit();assert(lobby.team_mixed_button.text=="MIXED • 4 ARENAS")
	lobby.team_two_button.pressed.emit();await until(func():return lobby.client.team_queued_mixed,true)
	assert(lobby.team_mixed_button.disabled and lobby.team_status.text.contains("MIXED"))
	for c in rivals:assert(c.request_team_queue(2,true))
	await until(func():return lobby.in_match and rivals.all(func(c):return not c.team_match_id.is_empty()),true)
	assert(lobby.client.team_state.ruleset==SiegeRankedDuel.CLOCKWORK_RULESET and lobby.client.team_state.gold==900)
	assert(lobby.arena.terrain.background.resource_path.ends_with("ranked-clockwork-painted.webp"))
	assert(lobby.layout.get_child(0).get_child(1).text.contains("CLOCKWORK GAUNTLET"))
	assert(int(lobby.client.team_state.seat)==0)
	var ally:SiegeRankedClient
	for c in rivals:
		if int(c.team_state.seat)==1:ally=c
	assert(ally!=null)
	lobby.team_details_button.pressed.emit();await process_frame;await process_frame
	assert(lobby.team_ping_buttons.size()==4 and lobby.team_ping_status.text=="ALLIED CALLOUT • READY")
	assert(lobby.get_viewport_rect().encloses(lobby.team_ping_status.get_global_rect()))
	for command in lobby.team_ping_buttons.values():assert(lobby.get_viewport_rect().encloses(command.get_global_rect()))
	lobby.team_ping_buttons.gate_b.pressed.emit()
	await until(func():return ally.team_state.get("team_pings",[]).size()==1,true)
	assert(ally.team_state.team_pings[0].kind=="gate_b" and not is_instance_valid(lobby.team_details))
	await until(func():return lobby.team_ping_panel.visible,true)
	assert(lobby.team_ping_banner.text=="YOU • GATE B" and lobby.team_ping_panel.mouse_filter==Control.MOUSE_FILTER_IGNORE)
	var cue:=lobby.arena.gate_callout()
	assert(cue.lane==1 and cue.cell==Vector2(lobby.arena.routes[1][0]) and cue.seat==0)
	lobby.arena_zoom_button.pressed.emit();await process_frame
	assert(lobby.arena_camera.minimap.visible and lobby.arena_camera.minimap.gate_callout_point().is_equal_approx(lobby.arena_camera.minimap.map_point(cue.cell)))
	lobby.arena_zoom_button.pressed.emit();await process_frame

	await process_frame
	assert(lobby.arena_camera.get_global_rect().encloses(lobby.team_ping_panel.get_global_rect()) and lobby.team_ping_panel.size.x>=210.0)
	assert(ally.team_action("ping",{"kind":"need_aid"}))
	await until(func():return lobby.team_ping_banner.text=="ALLY 2 • NEED AID",true)
	assert(lobby.arena.gate_callout().is_empty() and lobby.arena_camera.minimap.gate_callout_point()==Vector2(-1,-1))
	assert(lobby.client.team_state.gold==900)
	lobby.team_details_button.pressed.emit();await process_frame
	assert(lobby.team_ping_buttons.need_aid.disabled)
	var exact_remaining:=ceili(float(lobby.client.team_state.ping_wait_ticks)/SiegeRankedDuel.TICK_RATE)
	assert(exact_remaining in [1,2,3,4] and lobby.team_ping_status.text=="ALLIED CALLOUT • READY IN %ds"%exact_remaining)
	await until(func():return lobby.team_ping_availability(lobby.client.team_state)=="READY",true)
	assert(lobby.team_ping_status.text=="ALLIED CALLOUT • READY" and not lobby.team_ping_buttons.need_aid.disabled)

	lobby.close_team_details();await process_frame
	lobby.move_button.pressed.emit();tap(Vector2i(6,2));assert(ally.team_action("move",{"x":6,"y":2}))
	await until(func():return not lobby.client.team_pending and not ally.team_pending,true)
	for row in [[3,2,"frost"],[4,2,"spirit"],[1,1,"spirit"],[6,4,"tide"],[0,4,"spirit"],[4,5,"blade"],[8,1,"prism"]]:
		lobby.roster[row[2]].pressed.emit();tap(Vector2i(row[0],row[1]));assert(ally.team_action("place",{"kind":row[2],"x":row[0],"y":row[1]}))
		await until(func():return not lobby.client.team_pending and not ally.team_pending,true)
	lobby.ready_button.pressed.emit()
	for c in rivals:assert(c.team_action("ready"))
	var prepared:Array[int]=[];var ally_prepared:Array[int]=[];var seen_interrupt:=false
	for i in range(SiegeRankedDuel.MAX_TICKS+100):
		await pump(true)
		if not lobby.in_match:break
		var s:=lobby.client.team_state
		seen_interrupt=seen_interrupt or lobby.wave_forecast.text.contains("TIME LOCK INTERRUPTED")
		if s.phase=="build" and int(s.wave)>0 and int(s.wave) not in prepared and not lobby.client.team_pending:
			prepared.append(int(s.wave))
			if int(s.wave)==1:lobby.roster.flame.pressed.emit();tap(Vector2i(3,3))
			elif int(s.wave)==2:lobby.roster.thunder.pressed.emit();tap(Vector2i(7,2))
			await until(func():return not lobby.client.team_pending,true)
			if int(s.wave)==2:
				tap(Vector2i(3,2));lobby.upgrade_button.pressed.emit();await until(func():return not lobby.client.team_pending,true)
			lobby.ready_button.pressed.emit()
		if ally.team_state.phase=="build" and int(ally.team_state.wave)>0 and int(ally.team_state.wave) not in ally_prepared and not ally.team_pending:
			ally_prepared.append(int(ally.team_state.wave))
			if int(ally.team_state.wave)==1:assert(ally.team_action("place",{"kind":"flame","x":3,"y":3}))
			elif int(ally.team_state.wave)==2:assert(ally.team_action("place",{"kind":"thunder","x":7,"y":2}))
			await until(func():return not ally.team_pending,true)
			if int(ally.team_state.wave)==2:assert(ally.team_action("upgrade",{"x":3,"y":2}));await until(func():return not ally.team_pending,true)
			assert(ally.team_action("ready"))
		for c in rivals:
			if c!=ally and c.team_state.phase=="build" and not c.team_pending:c.team_action("ready")
	assert(seen_interrupt and not lobby.in_match and lobby.team_screen and lobby.client.team_result.result.team_scores[0]==[6.0,20.0,60.0])
	assert(lobby.client.team_result.delta==16 and lobby.team_rows.get_child(1).text.contains("Clockwork Gauntlet") and scene.campaign.export_backup()==original)
	var share:=lobby.team_result_share_text(lobby.client.team_result)
	assert(share.contains("PERFECT TEAM DEFENSE • 20/20 shrine") and share.contains("Clockwork Gauntlet"))
	var forfeit:Dictionary=lobby.client.team_result.duplicate(true);forfeit.result.forfeited_seats=[2]
	assert(not lobby.team_result_share_text(forfeit).contains("PERFECT TEAM DEFENSE"))
	print("NATIVE_TEAM_MIXED_UI PASS actual opt-in toggle, real Clockwork field, two perfect team defenses and Chronarch interruption, truthful map result, shared real gate marker, minimap clearing, visible exact server cooldown and re-enabled controls")
	for c in rivals:c.close()
	server.stop();scene.combat_audio.stop_all();scene.queue_free();await process_frame;quit()
