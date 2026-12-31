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
	assert(false,"real team signal condition missing")
func sync()->void:
	await until(func():return not l.client.vanguard_pending)
	for i in range(4):await pump(true)
func has_ping(c:SiegeVanguardLabClient,seat:int,kind:String,gate:int)->bool:
	return c.vanguard_state.get("pings",[]).any(func(p):return int(p.seat)==seat and p.kind==kind and int(p.gate)==gate and int(p.left)>0)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeVanguardLabServer.new(data,SiegeRankedLadder.new("user://vanguard-signal-accounts.json"));assert(server.enable_competitive_lab() and server.start(0)==OK)
	l=SiegeVanguardNetworkLobby.new();l.setup_network(data,4,server.port(),"user://vanguard-signal-human.json");root.add_child(l);l.size=Vector2(720,1280);await process_frame
	l.connect_button.pressed.emit()
	for i in range(7):
		var c:=SiegeVanguardLabClient.new("user://vanguard-signal-peer-%d.json"%i);peers.append(c);assert(c.connect_local(server.port())==OK)
	await until(func():return l.client.connected and peers.all(func(c):return c.connected))
	l.profile_field.text="Vanguard Signal";l.register_button.pressed.emit()
	for i in range(7):assert(peers[i].register_player("Vanguard Signal %d"%i))
	await until(func():return l.client.vanguard_enabled and peers.all(func(c):return c.authenticated and c.vanguard_advertised))
	for c in peers:assert(c.enable_vanguard())
	await until(func():return peers.all(func(c):return c.vanguard_enabled))
	l.size_buttons[4].pressed.emit();l.team_buttons[0].pressed.emit();l.room_field.text="SIGNAL";l.queue_button.pressed.emit()
	for i in range(7):assert(peers[i].queue_vanguard(4,0 if i<3 else 1,"SIGNAL"))
	await until(func():return l.active and peers.all(func(c):return not c.vanguard_match_id.is_empty()),true)
	await process_frame;await process_frame
	var local:=l.client;var row:Dictionary=server.vanguard_matches[local.vanguard_match_id];var game:SiegeVanguardMatch=row.game
	var view:=Rect2(Vector2.ZERO,Vector2(720,1280))
	assert(l.team_ping_button.visible and view.encloses(l.team_ping_button.get_global_rect()) and not l.team_ping_panel.visible)
	assert(l.squad_button.visible and view.encloses(l.squad_button.get_global_rect()))
	l.squad_button.pressed.emit();await process_frame;await process_frame
	assert(l.squad_dialog.visible and view.encloses(l.squad_dialog.get_ok_button().get_global_rect()) and l.squad_dialog.dialog_text.contains("GATE 4"))
	var initial:=SiegeVanguardSquadGuide.rows(local.vanguard_state)
	assert(initial.size()==4 and initial.all(func(r):return r.total==0))
	# A real teammate and a separate rival buy warriors. Only the teammate
	# appears in the accepted own-side squad overview.
	assert(peers[0].action_vanguard("recruit",{"kind":"bulwark","slot":6}))
	assert(peers[3].action_vanguard("recruit",{"kind":"ranger","slot":8}))
	await until(func():return not peers[0].vanguard_pending and not peers[3].vanguard_pending,true)
	await until(func():return SiegeVanguardSquadGuide.rows(local.vanguard_state)[int(peers[0].vanguard_state.seat)].total==1,true)
	var visible:=SiegeVanguardSquadGuide.rows(local.vanguard_state)
	assert(visible.reduce(func(sum,r):return sum+int(r.total),0)==1)
	assert(SiegeVanguardSquadGuide.rows(peers[3].vanguard_state).reduce(func(sum,r):return sum+int(r.total),0)==1)
	assert(l.squad_dialog.dialog_text.contains("1/1 warriors alive") and local.vanguard_state.gold==600 and local.vanguard_state.vanguard.embers==0)
	var ally_seat:=int(peers[0].vanguard_state.seat)
	assert(l.squad_dialog.squad_card_texts.size()==4 and l.squad_dialog.squad_card_texts[ally_seat].text.contains("WARRIORS 1/1"))
	for i in range(4):
		if i!=ally_seat:assert(l.squad_dialog.squad_card_texts[i].text.contains("WARRIORS 0/0"))

	l.squad_gate_buttons[3].pressed.emit();await process_frame
	assert(not l.squad_dialog.visible and l.active and l.client.authenticated and l.arena.zoom_index==1)
	var gate:Array=l.arena.geometry.routes[3][0]
	assert(l.arena.visible_cell(Vector2i(int(gate[0]),int(gate[1]))) and local.vanguard_state.gold==600)
	l.request_back();assert(l.arena.zoom_index==0 and l.active and l.client.authenticated)
	var gold_before:int=local.vanguard_state.gold;var ember_before:int=local.vanguard_state.vanguard.embers
	var raid_before:=l.raid_gate
	var seat:=int(local.vanguard_state.seat)
	l.team_ping_button.pressed.emit();await process_frame;await process_frame
	assert(l.team_ping_panel.visible and view.encloses(l.team_ping_gate_button.get_global_rect()))
	assert(view.encloses(l.team_ping_buttons.help.get_global_rect()) and view.encloses(l.team_ping_buttons.focus.get_global_rect()))
	while l.team_ping_gate!=3:l.team_ping_gate_button.pressed.emit()
	l.team_ping_buttons.help.pressed.emit();await sync()
	await until(func():return has_ping(local,seat,"help",3) and peers.slice(0,3).all(func(c):return has_ping(c,seat,"help",3)),true)
	assert(not l.team_ping_panel.visible and l.team_label.text.contains("HELP G4") and int(local.vanguard_state.gold)==gold_before and int(local.vanguard_state.vanguard.embers)==ember_before and l.raid_gate==raid_before)
	assert(peers.slice(3).all(func(c):return c.vanguard_state.pings.is_empty()))
	# Real enemy can't see markers; malformed duplicate marker is rejected by
	# the same accepted frame validator used by network clients.
	var frame:=local.vanguard_state.duplicate(true)
	frame.pings.append(frame.pings[0].duplicate())
	assert(not SiegeVanguardWire.frame(frame,local.vanguard_geometry))
	# Cooldown hides availability but never locks recruit/raid/camera.
	l.team_ping_button.pressed.emit();await process_frame
	assert(l.team_ping_buttons.focus.disabled and l.team_ping_panel.visible)
	l.request_back();assert(not l.team_ping_panel.visible and l.active)
	for i in range(125):await pump(true)
	assert(local.vanguard_state.pings.is_empty() and peers.all(func(c):return c.vanguard_state.pings.is_empty()))
	# Prepare true live auto-combat, then use a distinct signal during wave.
	var everyone:Array[SiegeVanguardLabClient]=[local];everyone.append_array(peers)
	for c in everyone:
		if int(c.vanguard_state.vanguard.owned)==0:
			assert(c.action_vanguard("recruit",{"kind":"bulwark","slot":6}));await until(func():return not c.vanguard_pending)
		await until(func():return int(c.vanguard_state.vanguard.owned)==1,true)
		assert(c.action_vanguard("ready"));await until(func():return not c.vanguard_pending)
	await until(func():return game.phase=="wave",true)
	await until(func():return local.vanguard_state.phase=="wave",true)
	l.team_ping_button.pressed.emit();await process_frame
	assert(l.team_ping_panel.visible and not l.team_ping_buttons.focus.disabled)
	l.team_ping_buttons.focus.pressed.emit();await sync()
	await until(func():return peers.slice(0,3).all(func(c):return has_ping(c,seat,"focus",3)),true)
	assert(local.vanguard_state.phase=="wave" and peers.slice(3).all(func(c):return c.vanguard_state.pings.is_empty()))
	assert(server.competitive_ladder.ledger.is_empty())
	for c in peers:c.close()
	l.queue_free();await process_frame;server.stop()
	print("VANGUARD_TEAM_SIGNAL PASS eight real authenticated clients, mobile HELP/FOCUS, exact gate, same-team only, no resource changes, cooldown/expiry, malformed duplicate rejection and live combat signals")
	quit()
