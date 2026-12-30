extends SceneTree
func _initialize()->void:call_deferred("run")
func find_button(node:Node,caption:String)->Button:
	if node is Button and node.text.begins_with(caption):return node
	for child in node.get_children():
		var result:=find_button(child,caption)
		if result!=null:return result
	return null
func best(a:SiegeSharedArena)->Vector2i:
	var found:=Vector2i(-1,-1);var score:=0.0
	for x in range(a.extent.x):
		for y in range(a.extent.y):
			var p:=Vector2i(x,y)
			if not a.build_hint(p):continue
			var n:=0.0
			for raw in a.geometry.routes[0]:
				if Vector2(p).distance_to(Vector2(raw[0],raw[1]))<=2.65:n+=1
			if n>score:score=n;found=p
	return found
func tap(a:SiegeSharedArena,p:Vector2i)->void:
	var e:=InputEventScreenTouch.new();e.index=0;e.position=a.point(Vector2(p));e.pressed=true;a._gui_input(e);e.pressed=false;a._gui_input(e)
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
	var previous:String=scene.campaign.export_backup();scene.home_modes.pressed.emit();await process_frame;find_button(scene,"CUSTOM GAMES").pressed.emit();await process_frame
	find_button(scene,"SHARED SIEGE • OFFLINE").pressed.emit();await process_frame;await process_frame
	var l:SiegeSharedLobby=scene.shared_lobby;assert(l.marathon_button.visible and not l.marathon_button.disabled and scene.get_viewport_rect().encloses(l.marathon_button.get_global_rect()))
	assert(l.marathon_button.icon.resource_path==SiegeSharedLobby.MARATHON_KEYART and l.marathon_button.icon.get_size()==Vector2(1536,1024))
	l.marathon_button.pressed.emit();await process_frame;await process_frame
	var c:SiegeSharedPracticeClient=l.client;assert(c.game.grand_marathon and l.wave_label.text=="WAVE\n0/8" and c.ws==null and l.arena.extent==Vector2i(27,27))
	assert(l.arena.terrain.art.resource_path==SiegeSharedTerrain.GRAND_ART and l.arena.terrain.art.get_width()==1536)
	var starter:int=c.shared_state.gold
	var pads:=SiegeSharedLobby.touch_report_pads(27);assert(pads.size()==5)
	for cell in pads:
		assert(l.arena.visible_cell(cell) and l.arena.build_hint(cell));tap(l.arena,cell)
	assert(c.shared_state.gold==starter-625 and l.arena.formation_count(0)==5)
	l.member_labels[0].pressed.emit();assert(l.arena.zoom_index>=1 and c.shared_state.gold==95)
	l.arena.set_zoom(0);l.map_button.pressed.emit();assert(l.minimap.visible and l.minimap.routes_cache.size()==4)
	l.map_button.pressed.emit();assert(not l.minimap.visible)
	l.ready_button.pressed.emit()
	for i in range(SiegeSharedMatch.MARATHON_MAX_TICKS+100):
		if c.game==null:break
		if c.game.phase=="build" and not c.game.ready.has(0):
			for t in c.shared_state.towers:
				if int(t.owner)==0 and int(t.upgrade_cost)>0 and int(t.upgrade_cost)<=int(c.shared_state.gold):
					tap(l.arena,Vector2i(t.cell[0],t.cell[1]));l.upgrade_button.pressed.emit();break
			l.ready_button.pressed.emit()
		c.advance_local(1.0/30.0)
	assert(c.game==null and c.shared_result.arena=="grand_marathon" and c.record_saved and c.records.get_record("shared:marathon:4").plays==1 and c.records.get_record("shared:grand:4").plays==0)
	assert(l.marathon_button.visible and scene.campaign.export_backup()==previous)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_GRAND_MARATHON_LOBBY PASS actual native 8-wave choice, original art, paid touch guardians, sector/minimap and offline separate earned record")
	quit()
