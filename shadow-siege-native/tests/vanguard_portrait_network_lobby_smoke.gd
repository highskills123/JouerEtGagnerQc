extends SceneTree
var server:SiegeVanguardLabServer
var l:SiegeVanguardNetworkLobby
var peers:Array[SiegeVanguardLabClient]=[]
func _initialize()->void:call_deferred("run")
func pump(tick:bool=false)->void:
	server.poll_network();l.client.poll()
	for c in peers:c.poll()
	if tick:server.advance_tick()
	OS.delay_msec(1);await process_frame
func until(check:Callable,tick:bool=false,limit:int=1800)->void:
	for i in range(limit):
		await pump(tick)
		if check.call():return
	assert(false,"actual Vanguard network UI condition absent")
func peer_action(c:SiegeVanguardLabClient,op:String,args:Dictionary={})->void:
	assert(c.action_vanguard(op,args));await until(func():return not c.vanguard_pending)
func sync_ui()->void:
	await until(func():return not l.client.vanguard_pending)
	for i in range(4):await pump(true)
func tap_slot(slot:int)->void:
	var route:Array=l.arena.geometry.routes[int(l.client.vanguard_state.seat)];var p:Array=route[slot]
	var e:=InputEventScreenTouch.new();e.index=0;e.position=l.arena.point(Vector2(float(p[0]),float(p[1])));e.pressed=true;l.arena._gui_input(e);e.pressed=false;l.arena._gui_input(e)
func play(n:int)->void:
	l.size_buttons[n].pressed.emit();l.variant_buttons[SiegeVanguardBoard.PORTRAIT_DUEL].pressed.emit();await process_frame;assert(l.map_preview.extent==Vector2i(13,17) and l.map_preview.route_cells()==33 and l.queue_button.text.contains("EMERALD STAIR"));l.team_buttons[0].pressed.emit();l.room_field.text="STAIRUI";l.queue_button.pressed.emit()
	var group:Array[SiegeVanguardLabClient]=[l.client]
	for i in range(n*2-1):
		var c:=peers[i];group.append(c);assert(c.queue_vanguard(n,0 if i<n-1 else 1,l.room_field.text,SiegeVanguardBoard.PORTRAIT_DUEL))
	await until(func():return l.active and group.all(func(c):return not c.vanguard_match_id.is_empty()),true)
	await process_frame;await process_frame
	var local:=l.client;var game:SiegeVanguardMatch=server.vanguard_matches[local.vanguard_match_id].game
	var own:=game.boards[0] as SiegeVanguardBoard;var seat:int=local.vanguard_state.seat
	assert(l.team_label.text.contains("PRIVATE LOCAL") and not l.pause_button.visible and not l.speed_button.visible and l.arena.extent==Vector2i(13,17) and l.arena.terrain.art.resource_path==SiegeVanguardTerrain.PORTRAIT_DUEL_ART and l.arena.board_rect.size.y/l.arena.size.y>.9)
	var view:=Rect2(Vector2.ZERO,Vector2(720,1280));assert(view.encloses(l.arena.get_global_rect()) and view.encloses(l.worker_button.get_global_rect()) and view.encloses(l.ready_button.get_global_rect()))
	for pair in [[6,"bulwark"],[8,"ranger"],[10,"arcanist"],[12,"vanguard"]]:
		l.roster_buttons[pair[1]].pressed.emit();tap_slot(pair[0]);assert(not l.recruit_button.disabled);l.recruit_button.pressed.emit();await sync_ui()
	assert(own.fighter_count(seat)==4 and own.seat_gold[seat]==75)
	l.worker_button.pressed.emit();await sync_ui();assert(game.workers[seat]==1)
	for c in group.slice(1):
		for pair in [[6,"bulwark"],[8,"ranger"],[10,"arcanist"],[12,"vanguard"]]:await peer_action(c,"recruit",{"slot":pair[0],"kind":pair[1]})
		await peer_action(c,"worker");await peer_action(c,"ready")
	l.ready_button.pressed.emit();await sync_ui()
	await until(func():return game.phase=="wave",true)
	var planned:=-1;var sent:=false
	for tick in range(18000):
		if game.finished:
			await pump(true)
			if group.all(func(c):return not c.vanguard_result.is_empty()):break
		elif game.phase=="build" and own.wave>0 and planned!=own.wave:
			planned=own.wave
			await until(func():return group.all(func(c):return c.vanguard_state.get("board_phase")=="build" and int(c.vanguard_state.get("wave",-1))==planned),true)
			l.raids_button.pressed.emit();await process_frame;await process_frame
			if n==4:
				for i in range(3):l.gate_button.pressed.emit()
			if not l.send_buttons.armor.disabled:l.send_buttons.armor.pressed.emit();await sync_ui();sent=true
			l.raids_button.pressed.emit();await process_frame;await process_frame
			for slot in [14,16,18,20]:
				if slot in own.formation_slots(seat) and own.seat_gold[seat]>=100 and own.fighter_count(seat)<8 and own.fighter_in_slot(seat,slot).is_empty():
					l.roster_buttons.vanguard.pressed.emit();tap_slot(slot);l.recruit_button.pressed.emit();await sync_ui()
			for c in group.slice(1):
				var side:int=c.vanguard_state.team;var p:int=c.vanguard_state.seat;var b:=game.boards[side] as SiegeVanguardBoard
				for slot in [14,16,18,20]:
					if slot in b.formation_slots(p) and b.seat_gold[p]>=100 and b.fighter_count(p)<8 and b.fighter_in_slot(p,slot).is_empty():await peer_action(c,"recruit",{"slot":slot,"kind":"vanguard"})
				await peer_action(c,"ready")
			l.ready_button.pressed.emit();await sync_ui()
		await pump(true)
	assert(game.finished and game.result.arena_variant==SiegeVanguardBoard.PORTRAIT_DUEL and sent and own.wave==6 and game.result.team_sent[0]>0)
	assert(group.all(func(c):return c.vanguard_result==local.vanguard_result) and l.message_label.text.contains("Unranked") and int(local.vanguard_state.wave)==6)
	print("VANGUARD_NETWORK_UI_COMPLETE ",n," ",game.result)
	l.ready_button.pressed.emit();await process_frame;assert(not l.active)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeVanguardLabServer.new(data,SiegeRankedLadder.new("user://vanguard-portrait-ui-accounts.json"));assert(server.start(0)==OK)
	l=SiegeVanguardNetworkLobby.new();l.setup_network(data,1,server.port(),"user://vanguard-portrait-ui-human.json");root.add_child(l);l.size=Vector2(720,1280);await process_frame
	l.connect_button.pressed.emit()
	for i in range(1):
		var c:=SiegeVanguardLabClient.new("user://vanguard-portrait-ui-peer-%d.json"%i);peers.append(c);assert(c.connect_local(server.port())==OK)
	await until(func():return l.client.connected and peers.all(func(c):return c.connected))
	l.profile_field.text="Vanguard UI";l.register_button.pressed.emit()
	for i in range(1):assert(peers[i].register_player("Vanguard UI Peer %d"%i))
	await until(func():return l.client.vanguard_enabled and peers.all(func(c):return c.authenticated and c.vanguard_advertised))
	for c in peers:assert(c.enable_vanguard())
	await until(func():return peers.all(func(c):return c.vanguard_enabled))
	await play(1)
	assert(server.ladder.matches.is_empty() and server.team_ladder.matches.is_empty())
	for c in peers:c.close()
	l.queue_free();await process_frame;server.stop()
	print("NATIVE_VANGUARD_PORTRAIT_NETWORK_LOBBY PASS actual painted 1v1 portrait private UI, independently authenticated opponent, six-wave auto-fight and true result")
	quit()
