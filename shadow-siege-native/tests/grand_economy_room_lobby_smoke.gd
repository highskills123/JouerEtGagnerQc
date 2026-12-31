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
	var queue:Array=lobby.client.shared_state.pending_lanes
	assert(queue.size()==model.upcoming_lane_counts().size())
	for lane in range(queue.size()):assert(int(queue[lane])==model.upcoming_lane_counts()[lane])
	var total:=0
	for lane in range(queue.size()):
		total+=int(queue[lane]);assert(lobby.gate_buttons[lane].text=="%d →%d"%[lane+1,int(queue[lane])])
	assert(lobby.status_label.text.contains("NEXT WAVE: %d enemies"%total))
	assert(viewport.encloses(lobby.status_label.get_global_rect()))
	await process_frame
	assert(lobby.shared_hud_icons.size()==3 and lobby.shared_hud_meters.size()==2)
	for key in lobby.shared_hud_icons:
		var icon:TextureRect=lobby.shared_hud_icons[key]
		assert(icon.is_visible_in_tree() and viewport.encloses(icon.get_global_rect()) and icon.size.x>=24)
		assert(icon.texture==SiegeSharedLobby.SHARED_HUD_ICONS[key])
		assert(icon.get_parent().get_parent().get_parent().get_theme_stylebox("panel").texture==SiegeSharedLobby.SHARED_HUD_FRAME)
	assert(is_equal_approx(lobby.shared_hud_meters.shrine.value,1.0) and is_zero_approx(lobby.shared_hud_meters.wave.value))
	assert(viewport.encloses(lobby.ready_button.get_global_rect()))
	for key in ["ready","map","signal","send"]:
		var button:Button=lobby.get(key+"_button")
		assert(button.icon==SiegeSharedLobby.SHARED_ACTION_ART[key] and button.is_visible_in_tree() and viewport.encloses(button.get_global_rect()))
	assert(lobby.ready_button.get_theme_stylebox("normal").texture==SiegeSharedLobby.SHARED_HUD_FRAME)
	var start_gold:int=lobby.client.shared_state.gold
	var initial_board:=lobby.arena.board_rect
	var initial_target:=lobby.shared_pad_target(0)
	assert(initial_target.zoom==0 and initial_target.width==27 and initial_target.phase=="build" and initial_target.wave==0 and initial_target.own==0 and initial_target.cell==Vector2i(3,11))
	lobby.member_labels[0].pressed.emit()
	assert(lobby.arena.zoom_index==1 and not lobby.arena.placement_guide_cells().is_empty())
	var zoom_target:=lobby.shared_pad_target(0)
	assert(zoom_target.zoom==1 and zoom_target.cell==initial_target.cell and not zoom_target.local.is_equal_approx(initial_target.local))
	assert(lobby.client.shared_state.gold==start_gold and lobby.client.shared_state.towers.is_empty())
	lobby.zoom_button.pressed.emit();lobby.zoom_button.pressed.emit()
	assert(lobby.arena.zoom_index==0 and lobby.arena.board_rect==initial_board)
	var target_after:=lobby.shared_pad_target(0)
	assert(target_after.zoom==0 and target_after.cell==initial_target.cell and target_after.local.is_equal_approx(initial_target.local) and lobby.arena.cell_at(target_after.local)==Vector2i(3,11))
	# The actual stale zoom coordinate demonstrably maps to another cell.
	assert(lobby.arena.cell_at(zoom_target.local)!=target_after.cell)
	tap(target_after.cell);await until(func():return lobby.client.shared_state.towers.size()==1 and not lobby.client.shared_pending)
	assert(lobby.client.shared_state.gold==start_gold-125 and lobby.arena.formation_count(0)==1 and lobby.shared_pad_target(0).own==1)
	assert(server.private_rooms.is_empty() and server.shared_matches.size()==1)
	await process_frame;await process_frame
	var actual_cell:=SiegeSharedLobby.touch_report_pads(27)[0]
	var state:Dictionary=lobby.client.shared_state.towers[0]
	var match_row:Dictionary=server.shared_matches.values()[0]
	var actual_board:SiegeSharedBoard=match_row.game.boards[0]
	var actual_tower:=actual_board.tower_at(actual_cell)
	var presented:=lobby.arena.current_selected_range()
	var summon:=lobby.arena.actors.summon_burst_view(int(state.id))
	assert(not summon.is_empty() and summon.owner==0 and summon.kind=="spirit" and summon.point.is_equal_approx(lobby.arena.point(Vector2(actual_cell))))
	assert(presented.id==state.id and presented.cell==actual_cell and is_equal_approx(presented.range,actual_board.guardian_range(actual_tower)) and is_equal_approx(presented.range,float(state.range)))
	var unique:Dictionary={}
	for lane in range(4):
		var expected:Array[Vector2i]=[]
		for p in actual_board.routes[lane]:
			if Vector2(actual_cell).distance_to(p)<=float(state.range):expected.append(Vector2i(p));unique[Vector2i(p)]=true
		assert(presented.by_lane[lane]==expected and presented.lane_counts[lane]==expected.size())
	assert(presented.unique_cells==unique.size() and presented.unique_cells>0 and lobby.selection_label.text.contains("R "))
	assert(lobby.arena.board_rect==initial_board,"selected range label must not shift the native shared map")
	var updates:=lobby.arena.selected_range_updates
	for i in range(8):await pump()
	assert(lobby.arena.current_selected_range()==presented and lobby.arena.selected_range_updates==updates)
	# Repeated presentation refreshes of the exact accepted selected row
	# must reuse the same route geometry, not rescan every frame.
	for i in range(500):lobby.arena.set_selected_range(state)
	assert(lobby.arena.selected_range_updates==updates and lobby.arena.current_selected_range()==presented)
	lobby.arena.set_zoom(1,Vector2(actual_cell));assert(lobby.arena.current_selected_range()==presented and lobby.arena.visible_cell(actual_cell))
	lobby.arena.set_zoom(0)
	var before_upgrade:=int(lobby.client.shared_state.gold)
	lobby.upgrade_button.pressed.emit()
	await until(func():return not lobby.client.shared_pending and int(lobby.client.shared_state.towers[0].level)==2)
	await process_frame
	var upgraded:=lobby.arena.current_selected_range()
	var burst:=lobby.arena.actors.upgrade_burst_view(int(state.id))
	assert(not burst.is_empty() and burst.owner==0 and burst.level==2 and burst.point.is_equal_approx(lobby.arena.point(Vector2(actual_cell))))
	assert(upgraded.level==2 and float(upgraded.range)>float(presented.range) and lobby.arena.selected_range_updates==updates+1 and int(lobby.client.shared_state.gold)<before_upgrade and is_equal_approx(upgraded.range,actual_board.guardian_range(actual_board.tower_at(actual_cell))))
	lobby.roster_buttons.blade.pressed.emit();await process_frame
	assert(lobby.arena.current_selected_range().is_empty() and not lobby.selection_label.text.contains("R "))
	for c in peers:c.close()
	lobby.queue_free();await process_frame;server.stop()
	print("NATIVE_GRAND_ECONOMY_ROOM_LOBBY PASS actual native Grand host, original art, explicit team move, eight real users, correct 0/8 HUD and paid touch")
	quit()
