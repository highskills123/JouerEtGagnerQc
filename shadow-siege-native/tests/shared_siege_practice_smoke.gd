extends SceneTree
func _initialize()->void:call_deferred("run")
func find_button(node:Node,caption:String)->Button:
	if node is Button and node.text.begins_with(caption):return node
	for child in node.get_children():
		var result:=find_button(child,caption)
		if result!=null:return result
	return null
func pad(a:SiegeSharedArena)->Vector2i:
	var best:=Vector2i(-1,-1);var score:float=-1
	for x in range(a.extent.x):
		for y in range(a.extent.y):
			var cell:=Vector2i(x,y)
			if not a.build_hint(cell):continue
			var n:float=0
			for raw in a.geometry.routes[0]:
				if Vector2(cell).distance_to(Vector2(float(raw[0]),float(raw[1])))<=2.65:n+=1
			if n>score:score=n;best=cell
	assert(score>0);return best
func tap_cell(lobby:SiegeSharedLobby,cell:Vector2i)->void:
	var touch:=InputEventScreenTouch.new();touch.index=0;touch.position=lobby.arena.point(Vector2(cell));touch.pressed=true;lobby.arena._gui_input(touch)
	touch.pressed=false;lobby.arena._gui_input(touch)
func play(lobby:SiegeSharedLobby,size:int)->void:
	if size==2:lobby.two_button.pressed.emit()
	else:lobby.four_button.pressed.emit()
	await process_frame;await process_frame
	var c:SiegeSharedPracticeClient=lobby.client
	assert(c.game!=null and c.ws==null and c.identity.is_empty() and lobby.practice_mode and lobby.in_match)
	var view:=Rect2(Vector2.ZERO,Vector2(720,1280))
	assert(view.encloses(lobby.arena.get_global_rect()) and view.encloses(lobby.pause_button.get_global_rect()))
	assert(lobby.member_labels[0].text.contains("YOU") and lobby.member_labels[1].text.contains("AI"))
	assert(lobby.status_label.text.contains("Offline"))
	assert(view.encloses(lobby.map_button.get_global_rect()) and not lobby.minimap.visible)
	var initial_gold:int=int(c.shared_state.gold)
	lobby.map_button.pressed.emit();await process_frame
	assert(lobby.minimap.visible and lobby.map_button.text=="HIDE MAP")
	var gate:Array=lobby.arena.geometry.routes[size-1][0]
	var mp:=lobby.minimap.map_point(Vector2(gate[0],gate[1]))
	var event:=InputEventScreenTouch.new();event.index=1;event.position=mp;event.pressed=true;lobby.minimap._gui_input(event);event.pressed=false;lobby.minimap._gui_input(event)
	assert(lobby.arena.zoom_index>=1 and lobby.arena.visible_cell(Vector2i(gate[0],gate[1])) and c.shared_state.gold==initial_gold)
	lobby.map_button.pressed.emit();lobby.arena.set_zoom(0)
	assert(not lobby.minimap.visible)

	for i in range(5):
		var cell:=SiegeSharedLobby.touch_report_pads(lobby.arena.extent.x)[i];assert(lobby.arena.visible_cell(cell) and lobby.arena.build_hint(cell));tap_cell(lobby,cell)
	assert(c.shared_state.gold==95 and c.game.boards[0].owned_count(0)==5)
	assert(lobby.pause_button.icon==SiegeSharedLobby.SHARED_ACTION_ART.pause)
	lobby.pause_button.pressed.emit()
	assert(lobby.pause_button.icon==SiegeSharedLobby.SHARED_ACTION_ART.ready);var frozen:=c.game.tick
	for i in range(20):c.advance_local(1.0/30.0)
	assert(c.game.tick==frozen and lobby.pause_button.text=="RESUME")
	lobby.pause_button.pressed.emit()
	c.set_suspended(true);c.advance_local(.25);assert(c.game.tick==frozen);c.set_suspended(false)
	var saw_enemy:=false;var saw_ai:=false;var saw_rival:=false;var seen_boss:=false
	for i in range(SiegeSharedMatch.MAX_TICKS+100):
		if c.game==null:break
		if c.game.phase=="build" and not c.game.ready.has(0):lobby.ready_button.pressed.emit()
		c.advance_local(1.0/30.0)
		if c.game==null:break
		if c.shared_state.towers.any(func(t):return int(t.owner)>0):saw_ai=true
		if c.game.boards[1].towers.size()>0:saw_rival=true
		if not c.shared_state.enemies.is_empty():saw_enemy=true
		assert(absf(lobby.shared_hud_meters.shrine.value-float(c.shared_state.lives)/float(c.shared_state.max_lives))<=.001)
		assert(absf(lobby.shared_hud_meters.wave.value-float(c.shared_state.own_score[0])/float(c.shared_geometry.waves))<=.001)
		if lobby.arena.shrine_threat_count>0:
			assert(lobby.shrine_label.text.contains("%d NEAR"%lobby.arena.shrine_threat_count))
		for lane in range(lobby.arena.threat_lanes.size()):
			var threats:int=lobby.arena.threat_lanes[lane]
			var waiting:=int(c.shared_state.pending_lanes[lane])
			var forecast:="%d →%d"%[lane+1,waiting] if c.shared_state.phase=="build" and c.shared_state.board_phase=="build" and waiting>0 else str(lane+1)
			assert(lobby.gate_buttons[lane].text==("%d !%d"%[lane+1,threats] if threats>0 else forecast))
		if c.shared_state.enemies.any(func(e):return e.kind=="sovereign"):
			seen_boss=true
			if lobby.arena.active_boss_count>0:assert(lobby.rival_label.text.contains("BOSS • G"))
	assert(c.game==null and not lobby.in_match and not c.shared_result.is_empty() and saw_enemy and saw_ai and saw_rival and seen_boss)
	assert(c.shared_result.team_size==size and c.shared_result.team_scores.size()==2 and c.ws==null)
	print("OFFLINE_SHARED_REAL ",size,"v",size," actual user placement, AI teammates/rivals, true boss and result ",c.shared_result)
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
	var stable:String=scene.campaign.export_backup()
	scene.home_modes.pressed.emit();await process_frame;find_button(scene,"CUSTOM GAMES").pressed.emit();await process_frame;await process_frame
	var card:=find_button(scene,"SHARED SIEGE • OFFLINE REHEARSAL");assert(card!=null and scene.get_viewport_rect().encloses(card.get_global_rect()))
	card.pressed.emit();await process_frame;await process_frame
	var lobby:SiegeSharedLobby=scene.shared_lobby
	assert(lobby.practice_mode and not lobby.connect_button.visible and not lobby.two_button.disabled and not lobby.four_button.disabled)
	await play(lobby,2);await play(lobby,4)
	assert(scene.campaign.export_backup()==stable)
	scene.handle_native_back();await process_frame;assert(scene.custom_games_open)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_SHARED_PRACTICE PASS actual native offline AI team rehearsal, legal human touches, pause/resume, real outcomes and no network/rank")
	quit()
