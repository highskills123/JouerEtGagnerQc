extends SceneTree
var server:SiegeTowerWarsLabServer
var lobby:SiegeSharedLobby
var peers:Array[SiegeTowerWarsLabClient]=[]
func _initialize()->void:call_deferred("run")
func pump()->void:
	server.poll_network();lobby.client.poll()
	for c in peers:c.poll()
	server.advance_tick();OS.delay_msec(1);await process_frame
func until(check:Callable,limit:int=2200)->void:
	for i in range(limit):
		await pump()
		if check.call():return
	assert(false,"private native room UI state missing")
func tap(cell:Vector2i)->void:
	var e:=InputEventScreenTouch.new();e.index=0;e.position=lobby.arena.point(Vector2(cell));e.pressed=true;lobby.arena._gui_input(e);e.pressed=false;lobby.arena._gui_input(e)
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	server=SiegeTowerWarsLabServer.new(catalog,SiegeRankedLadder.new("user://room-ui-ladder.json"));assert(server.start(0)==OK)
	lobby=SiegeSharedLobby.new();lobby.setup(catalog,server.port(),"user://economy-room-ui-host.json",false,false,true);root.add_child(lobby);lobby.size=Vector2(720,1280);await process_frame
	lobby.connect_button.pressed.emit()
	for i in range(7):
		var c:=SiegeTowerWarsLabClient.new("user://room-ui-peer-%d.json"%i);peers.append(c);assert(c.connect_local(server.port())==OK)
	await until(func():return lobby.client.connected and peers.all(func(c):return c.connected))
	lobby.name_field.text="Room UI Host";lobby.register_button.pressed.emit()
	for i in range(7):assert(peers[i].register_player("Room UI Player %d"%i))
	await until(func():return lobby.client.shared_enabled and peers.all(func(c):return c.authenticated and c.private_room_advertised))
	for c in peers:assert(c.enable_shared())
	await until(func():return peers.all(func(c):return c.shared_enabled))
	var viewport:=Rect2(Vector2.ZERO,Vector2(720,1280))
	assert(lobby.room_button.visible and viewport.encloses(lobby.room_button.get_global_rect()))
	lobby.room_button.pressed.emit();await process_frame;await process_frame
	assert(lobby.private_view and viewport.encloses(lobby.room_create_buttons.GRAND_ECONOMY.get_global_rect()) and viewport.encloses(lobby.room_join_button.get_global_rect()))
	lobby.room_create_buttons.GRAND_ECONOMY.pressed.emit();await until(func():return not lobby.client.private_room.is_empty())
	await process_frame;await process_frame
	assert(lobby.room_start_button.disabled and lobby.room_member_labels.size()==8 and viewport.encloses(lobby.room_start_button.get_global_rect()))
	assert(lobby.room_art.is_visible_in_tree() and lobby.room_art.texture.resource_path==SiegeSharedTerrain.GRAND_ECONOMY_ART)
	var preview:=lobby.room_art as SiegeGrandRoomPreview
	var model:=SiegeGrandEconomyBoard.new(catalog)
	assert(preview!=null and preview.routes==model.routes and preview.routes.size()==4 and preview.extent==model.extent and preview.shrine==model.shrine)
	var map_rect:=preview.content_rect()
	assert(map_rect.size.x>=100 and Rect2(Vector2.ZERO,preview.size).encloses(map_rect))
	for lane in range(4):
		assert(preview.routes[lane].size()==24 and preview.routes[lane][-1]==Vector2(preview.shrine))
		for cell in preview.routes[lane]:assert(map_rect.has_point(preview.cell_point(cell)))
	assert(model.towers.is_empty() and model.wave==0)

	assert(lobby.room_capacity_label.text.contains("1/8 PLAYERS") and lobby.room_team_headers[0].text.contains("1/4") and lobby.room_team_headers[1].text.contains("0/4"))
	assert(lobby.room_team_buttons[0].disabled and not lobby.room_team_buttons[1].disabled and lobby.room_start_button.text=="WAITING FOR 7 PLAYERS")
	var code:String=lobby.client.private_room.code
	lobby.room_team_buttons[1].pressed.emit();await until(func():return lobby.client.private_room.members.any(func(m):return m.you and int(m.team)==1))
	lobby.room_team_buttons[0].pressed.emit();await until(func():return lobby.client.private_room.members.any(func(m):return m.you and int(m.team)==0))
	for i in range(7):
		assert(peers[i].join_private_room(code,0 if i<3 else 1))
		await until(func():return not peers[i].private_room.is_empty())
	await until(func():return lobby.client.private_room.can_start)
	await process_frame;await process_frame
	assert(not lobby.room_start_button.disabled and viewport.encloses(lobby.room_start_button.get_global_rect()) and lobby.room_member_labels.any(func(l):return l.text.contains("Room UI Player 6")))
	assert(lobby.room_capacity_label.text.contains("GRAND EMBER EXCHANGE") and lobby.room_capacity_label.text.contains("8/8 PLAYERS") and lobby.room_team_headers[0].text.contains("4/4") and lobby.room_team_headers[1].text.contains("4/4"))
	assert(lobby.room_team_buttons[0].disabled and lobby.room_team_buttons[1].disabled and lobby.room_start_button.text=="START MATCH")
	lobby.room_start_button.pressed.emit();await until(func():return lobby.in_match and peers.all(func(c):return not c.shared_match_id.is_empty()))
	assert(lobby.arena.extent==Vector2i(27,27) and lobby.client.shared_state.tower_wars.ruleset==SiegeGrandEconomyMatch.GRAND_ECONOMY_RULESET and lobby.wave_label.text=="WAVE\n0/8" and not lobby.private_view and lobby.client.private_room.is_empty())
	assert(lobby.arena.terrain.art.resource_path==SiegeSharedTerrain.GRAND_ECONOMY_ART and lobby.arena.terrain.art.get_size()==Vector2(1536,1536))
	var start_gold:int=lobby.client.shared_state.gold
	tap(SiegeSharedLobby.touch_report_pads(27)[0]);await until(func():return lobby.client.shared_state.towers.size()==1 and not lobby.client.shared_pending)
	assert(lobby.client.shared_state.gold==start_gold-125 and lobby.arena.formation_count(0)==1)
	assert(server.private_rooms.is_empty() and server.shared_matches.size()==1)
	for c in peers:c.close()
	lobby.queue_free();await process_frame;server.stop()
	print("NATIVE_GRAND_ECONOMY_ROOM_LOBBY PASS actual native Grand host, original art, explicit team move, eight real users, correct 0/8 HUD and paid touch")
	quit()
