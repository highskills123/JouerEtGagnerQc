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
func buy(lobby:SiegeMazeLobby,kind:String)->void:
	lobby.roster_buttons[kind].pressed.emit()
	var cell:=best(lobby.battle,kind);assert(lobby.arena.visible_cell(cell))
	var touch:=InputEventScreenTouch.new();touch.index=0;touch.position=lobby.arena.point(Vector2(cell));touch.pressed=true;lobby.arena._gui_input(touch);touch.pressed=false;lobby.arena._gui_input(touch)
	var before:=lobby.battle.gold;var prior:=lobby.battle.path.duplicate()
	assert(not lobby.arena.proposed.is_empty() and lobby.battle.gold==before and lobby.battle.path==prior and not lobby.build_button.disabled)
	lobby.build_button.pressed.emit()
	assert(lobby.battle.gold==before-int(lobby.catalog.towers[kind].cost) and not lobby.battle.tower_at(cell).is_empty())

func tap_cell(lobby:SiegeMazeLobby,cell:Vector2i)->void:
	var t:=InputEventScreenTouch.new();t.index=0;t.position=lobby.arena.point(Vector2(cell));t.pressed=true;lobby.arena._gui_input(t);t.pressed=false;lobby.arena._gui_input(t)
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
	var stable:String=scene.campaign.export_backup()
	scene.home_modes.pressed.emit();await process_frame;find_button(scene,"CUSTOM GAMES").pressed.emit();await process_frame;await process_frame
	var card:=find_button(scene,"MAZE TD");assert(card!=null and card.text.contains("HEROIC"))
	card.pressed.emit();await process_frame;await process_frame
	var l:SiegeMazeLobby=scene.maze_lobby;assert(l.battle.map.waves==5 and scene.get_viewport_rect().encloses(l.difficulty_button.get_global_rect()))
	l.difficulty_button.pressed.emit();await process_frame;await process_frame
	assert(l.battle.maze_heroic and l.battle.map.waves==8 and l.wave_label.text=="WAVE\n0/8" and l.arena.terrain.pillars.size()==8)
	assert(l.arena.terrain.art.resource_path==SiegeMazeTerrain.HEROIC_ART and l.arena.terrain.art.get_width()==1536 and l.arena.terrain.art.get_height()==1056)
	l.difficulty_button.pressed.emit();await process_frame;await process_frame
	assert(not l.battle.maze_heroic and l.battle.map.waves==5 and l.arena.terrain.art.resource_path==SiegeMazeTerrain.MAZE_ART)
	l.difficulty_button.pressed.emit();await process_frame;await process_frame
	for i in range(6):buy(l,"blade")
	assert(not l.difficulty_button.visible and not l.can_change_difficulty())
	var current:=l.battle;l.toggle_difficulty();assert(l.battle==current and l.battle.maze_heroic)
	while l.battle.gold>=int(l.catalog.towers.spirit.cost) and l.battle.towers.size()<l.battle.guardian_capacity:buy(l,"spirit")
	for wave in range(1,9):
		l.wave_button.pressed.emit();assert(l.battle.phase=="wave")
		for i in range(20000):
			if l.battle.skill_cd<=0 and not l.battle.enemies.is_empty():
				l.spell_button.pressed.emit();tap_cell(l,Vector2i(l.battle.point(l.battle.enemies[0]).round()))
			l.advance_simulation(1.0/30.0)
			if l.battle.phase!="wave":break
		if l.battle.phase=="build":
			while l.battle.gold>=int(l.catalog.towers.spirit.cost) and l.battle.towers.size()<l.battle.guardian_capacity:buy(l,"spirit")
		assert(l.battle.phase in ["build","won"])
	assert(l.battle.phase=="won" and l.battle.wave==8 and l.record_saved and l.difficulty_button.visible and l.records.get_record("maze:heroic").wins==1 and l.records.get_record("maze").plays==0)
	assert(scene.campaign.export_backup()==stable)
	print("NATIVE_MAZE_HEROIC_LOBBY PASS visible Story/Heroic control, eight-wave real paid maze and actual spells, independent record and campaign")
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;quit()
