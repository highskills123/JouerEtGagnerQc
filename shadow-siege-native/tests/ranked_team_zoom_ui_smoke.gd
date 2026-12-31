extends SceneTree
func _initialize()->void:call_deferred("run")
func tap(board:SiegeRankedArena,cell:Vector2i,pressed:bool)->void:
	var event:=InputEventScreenTouch.new();event.index=0;event.pressed=pressed;event.position=board.point(Vector2(cell));board._gui_input(event)
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;scene.set_process(false)
	var old:String=scene.campaign.export_backup()
	scene.show_ranked_lobby();await process_frame;await process_frame
	var lobby:SiegeRankedLobby=scene.ranked_lobby;lobby.set_process(false)
	lobby.practice_four_button.pressed.emit();await process_frame
	lobby.practice_map_buttons[SiegeRankedDuel.RULESET].pressed.emit();await process_frame;await process_frame
	assert(lobby.practice_formation_badge.text=="FORMATION\n1 / 4" and lobby.get_viewport_rect().encloses(lobby.practice_formation_badge.get_global_rect()))
	var board:=lobby.arena;var camera:Control=lobby.arena_camera
	assert(board.size==camera.size and camera.zoom==1.0 and lobby.get_viewport_rect().encloses(camera.get_global_rect()))
	var old_size:Vector2=board.size
	assert(lobby.get_viewport_rect().encloses(lobby.arena_zoom_button.get_global_rect()) and lobby.get_viewport_rect().encloses(lobby.team_details_button.get_global_rect()))
	var initial_gold:=int(lobby.battle_state().gold)
	tap(board,Vector2i(4,4),true)
	var overview_drag:=InputEventScreenDrag.new();overview_drag.index=0;overview_drag.relative=Vector2(-80,-40);board._gui_input(overview_drag)
	assert(camera.zoom==1.35 and lobby.arena_zoom_button.text=="ZOOM −" and int(lobby.battle_state().gold)==initial_gold)
	tap(board,Vector2i(4,4),false);assert(lobby.battle_state().towers.is_empty())
	lobby.arena_zoom_button.pressed.emit();await process_frame;assert(camera.zoom==1.0)
	lobby.arena_zoom_button.pressed.emit();await process_frame
	assert(camera.zoom==1.35 and board.size.is_equal_approx(old_size*1.35) and board.camera_touch and camera.clip_contents)
	assert(camera.minimap.visible and camera.get_global_rect().encloses(camera.minimap.get_global_rect()))
	var first_region:Rect2=camera.minimap.viewport_region
	var original_gold:=int(lobby.battle_state().gold)
	assert(is_equal_approx(first_region.size.x,1.0/1.35))
	var map_tap:=InputEventScreenTouch.new();map_tap.pressed=true;map_tap.position=camera.minimap.size-Vector2(10,10);camera.minimap._gui_input(map_tap)
	assert(camera.minimap.viewport_region.position!=first_region.position and int(lobby.battle_state().gold)==original_gold and lobby.battle_state().towers.is_empty())
	assert(camera.minimap.viewport_rect_on_map().size.x<camera.minimap.map_rect().size.x)
	assert(lobby.get_viewport_rect().encloses(camera.get_global_rect()))
	var gold:=int(lobby.battle_state().gold)
	lobby.roster.spirit.pressed.emit()
	tap(board,Vector2i(4,4),true)
	var before:=board.position
	var drag:=InputEventScreenDrag.new();drag.index=0;drag.relative=Vector2(70,45);board._gui_input(drag)
	assert(board.position!=before)
	tap(board,Vector2i(4,4),false)
	assert(lobby.battle_state().gold==gold and lobby.battle_state().towers.is_empty())
	camera.pan_by(Vector2(999,999))
	assert(camera.visible_cell(Vector2i(4,2)))
	tap(board,Vector2i(4,2),true);assert(lobby.battle_state().towers.is_empty())
	tap(board,Vector2i(4,2),false)
	assert(lobby.battle_state().towers.size()==1 and lobby.battle_state().gold==gold-125)
	tap(board,Vector2i(4,4),true)
	lobby.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	lobby.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	tap(board,Vector2i(4,4),false)
	assert(lobby.battle_state().towers.size()==1)
	scene.handle_native_back();await process_frame
	assert(camera.zoom==1.0 and board.size==camera.size and not camera.minimap.visible and lobby.in_match and not is_instance_valid(lobby.leave_dialog))
	lobby.ready_button.pressed.emit()
	var live:=false
	for i in range(200):
		lobby.advance_team_practice(.25)
		if not lobby.battle_state().projectiles.is_empty():live=true;break
		if i%20==0:await process_frame
	assert(live)
	lobby.arena_zoom_button.pressed.emit();await process_frame
	assert(camera.zoom==1.35 and not lobby.arena.state.projectiles.is_empty())
	assert(lobby.client.ws==null and lobby.client.identity.is_empty())
	lobby.arena_zoom_button.pressed.emit();lobby.request_leave();lobby.leave_dialog.confirmed.emit();await process_frame
	assert(scene.campaign.export_backup()==old)
	scene.queue_free();await process_frame
	print("NATIVE_RANKED_ZOOM_UI PASS real 4v4 enlarged arena, actual minimap navigation and pan no spend, release legal guardian, pause cancels gesture, Back restores whole view, actual projectile still visible, campaign unchanged")
	quit()
