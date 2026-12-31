extends SceneTree
func _initialize()->void:call_deferred("run")
func find_button(node:Node,caption:String)->Button:
	if node is Button and node.text.begins_with(caption):return node
	for child in node.get_children():
		var result:=find_button(child,caption)
		if result!=null:return result
	return null
func best(b:SiegeMazeBattle,kind:String)->Vector2i:
	var chosen:=Vector2i(-1,-1);var best_score:float=-1
	for x in range(b.board_extent().x):
		for y in range(b.board_extent().y):
			var cell:=Vector2i(x,y);var route:=b.candidate_route(cell)
			if route.is_empty():continue
			var score:=float(route.size()-b.path.size())*2.0
			for at in route:
				if Vector2(cell).distance_to(at)<=float(b.data.towers[kind].range):score+=1
			if score>best_score:best_score=score;chosen=cell
	return chosen
func tap_cell(l:SiegeMazeLobby,cell:Vector2i)->void:
	var event:=InputEventScreenTouch.new();event.index=0;event.position=l.arena.point(Vector2(cell));event.pressed=true;l.arena._gui_input(event);event.pressed=false;l.arena._gui_input(event)
func buy(l:SiegeMazeLobby,kind:String)->void:
	l.roster_buttons[kind].pressed.emit()
	var cell:=best(l.battle,kind);assert(l.arena.visible_cell(cell))
	var before:=l.battle.gold;var path:=l.battle.path.duplicate()
	tap_cell(l,cell)
	assert(l.battle.gold==before and l.battle.path==path and not l.arena.proposed.is_empty() and not l.build_button.disabled)
	l.build_button.pressed.emit()
	assert(l.battle.gold==before-int(l.catalog.towers[kind].cost) and not l.battle.tower_at(cell).is_empty())
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
	var stable:String=scene.campaign.export_backup()
	scene.home_modes.pressed.emit();await process_frame;find_button(scene,"CUSTOM GAMES").pressed.emit();await process_frame;await process_frame
	var card:=find_button(scene,"MAZE TD");assert(card!=null and card.text.contains("CATACOMBS 0/8"))
	card.pressed.emit();await process_frame;await process_frame
	var l:SiegeMazeLobby=scene.maze_lobby
	assert(l.battle.board_extent()==Vector2i(16,11) and scene.get_viewport_rect().encloses(l.arena_button.get_global_rect()))
	l.arena_button.pressed.emit();await process_frame;await process_frame
	assert(l.battle.maze_catacombs and not l.battle.maze_heroic and l.battle.board_extent()==Vector2i(10,18) and l.arena.board_rect.size.y/l.arena.size.y>=.98)
	assert(l.arena.terrain.art.resource_path==SiegeMazeTerrain.CATACOMBS_ART and l.difficulty_button.visible and l.arena_button.visible)
	l.arena_button.pressed.emit();await process_frame;await process_frame
	assert(not l.battle.maze_catacombs and l.arena.terrain.art.resource_path==SiegeMazeTerrain.MAZE_ART)
	l.arena_button.pressed.emit();await process_frame;await process_frame
	l.difficulty_button.pressed.emit();await process_frame;await process_frame
	assert(l.battle.maze_catacombs and l.battle.maze_heroic and l.battle.maze_blocks.size()==21 and l.wave_label.text=="WAVE\n0/8" and l.arena_title.text.contains("HEROIC CATACOMBS"))
	assert(l.solo_stats.size()==3 and is_equal_approx(l.solo_stats.shrine.meter.value,1.0) and is_zero_approx(l.solo_stats.wave.meter.value))
	for key in l.solo_stats:
		var stat:Dictionary=l.solo_stats[key]
		assert(stat.icon.texture==SiegeSoloHud.ICONS[key] and stat.icon.is_visible_in_tree() and scene.get_viewport_rect().encloses(stat.icon.get_global_rect()))
		assert(stat.panel.get_theme_stylebox("panel").texture==SiegeSoloHud.FRAME)
	assert(l.build_button.icon==SiegeSoloHud.ACTIONS.build and l.wave_button.icon==SiegeSoloHud.ACTIONS.wave and l.spell_button.icon==SiegeSoloHud.ACTIONS.spell)
	assert(l.build_button.get_theme_stylebox("normal").texture==SiegeSoloHud.FRAME and l.wave_button.get_theme_stylebox("normal").texture==SiegeSoloHud.FRAME)
	for control in [l.arena,l.arena_button,l.difficulty_button,l.wave_button,l.roster,l.speed_button,l.pause_button,l.build_button]:
		assert(scene.get_viewport_rect().encloses(control.get_global_rect()))
	for i in range(6):buy(l,"blade")
	assert(not l.arena_button.visible and not l.difficulty_button.visible and not l.can_change_difficulty())
	var current:=l.battle;l.toggle_arena();l.toggle_difficulty();assert(l.battle==current and l.battle.maze_catacombs and l.battle.maze_heroic)
	while l.battle.gold>=int(l.catalog.towers.spirit.cost) and l.battle.towers.size()<l.battle.guardian_capacity:buy(l,"spirit")
	for wave in range(1,9):
		var forecast:=l.battle.next_wave_forecast()
		assert(l.route_label.text.contains("NEXT %d • %d FOES"%[wave,forecast.total]))
		if forecast.bosses.size()==2:assert(l.route_label.text.contains("2 BOSSES"))
		l.wave_button.pressed.emit();assert(l.battle.phase=="wave" and l.spell_button.visible and l.spell_button.icon==SiegeSoloHud.ACTIONS.spell)
		assert(not l.route_label.text.contains("NEXT ") and l.battle.next_wave_forecast().is_empty())
		for i in range(20000):
			if l.battle.skill_cd<=0 and not l.battle.enemies.is_empty():
				l.spell_button.pressed.emit();tap_cell(l,Vector2i(l.battle.point(l.battle.enemies[0]).round()))
			l.advance_simulation(1.0/30.0)
			if l.battle.phase!="wave":break
		if l.battle.phase=="build":
			while l.battle.gold>=int(l.catalog.towers.spirit.cost) and l.battle.towers.size()<l.battle.guardian_capacity:buy(l,"spirit")
		assert(l.battle.phase in ["build","won"] and absf(l.solo_stats.wave.meter.value-float(wave)/8.0)<=.001)
	assert(l.battle.phase=="won" and l.battle.wave==8 and l.battle.lives==12 and l.record_saved and l.arena_button.visible and l.difficulty_button.visible)
	assert(l.records.get_record("maze:catacombs:heroic").wins==1 and l.records.get_record("maze:catacombs:heroic").best_route==l.battle.longest_route)
	assert(l.records.get_record("maze").plays==0 and l.records.get_record("maze:heroic").plays==0 and l.records.get_record("maze:catacombs:story").plays==0)
	assert(scene.campaign.export_backup()==stable)
	scene.handle_native_back();await process_frame;assert(scene.custom_games_open)
	assert(find_button(scene,"MAZE TD").text.contains("CATACOMBS 8/8"))
	scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_MAZE_CATACOMBS_LOBBY PASS actual native portrait map selector, Heroic eight-wave 12/12 paid construction, locked controls, isolated journal and campaign")
	quit()
