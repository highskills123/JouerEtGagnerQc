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
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
	var stable:String=scene.campaign.export_backup()
	scene.home_modes.pressed.emit();await process_frame;find_button(scene,"CUSTOM GAMES").pressed.emit();await process_frame;await process_frame
	var card:=find_button(scene,"MAZE TD");assert(card!=null and scene.get_viewport_rect().encloses(card.get_global_rect()))
	card.pressed.emit();await process_frame;await process_frame
	var lobby:SiegeMazeLobby=scene.maze_lobby;assert(is_instance_valid(lobby) and scene.get_viewport_rect().encloses(lobby.arena.get_global_rect()))
	for i in range(5):buy(lobby,"blade")
	for i in range(4):buy(lobby,"spirit")
	assert(lobby.battle.path.size()>16 and lobby.route_label.text.contains("REAL PATH"))
	for wave in range(1,6):
		lobby.wave_button.pressed.emit();assert(lobby.battle.phase=="wave")
		if wave==1:
			lobby.pause_button.pressed.emit();assert(lobby.pause_button.icon==SiegeSoloHud.ACTIONS.wave);var elapsed:=lobby.battle.elapsed;lobby.advance_simulation(.25);assert(lobby.battle.elapsed==elapsed);lobby.pause_button.pressed.emit();assert(lobby.pause_button.icon==SiegeSoloHud.ACTIONS.pause)
		for i in range(8000):
			lobby.advance_simulation(1.0/30.0)
			if lobby.battle.phase!="wave":break
		if lobby.battle.phase=="build":
			for i in range(3):
				if lobby.battle.gold>=125 and lobby.battle.towers.size()<lobby.battle.guardian_capacity:buy(lobby,"spirit")
		assert(lobby.battle.phase in ["build","won"])
	assert(lobby.battle.phase=="won" and lobby.message_label.text.contains("VICTORY"))
	assert(scene.campaign.export_backup()==stable)
	scene.handle_native_back();await process_frame;assert(scene.custom_games_open)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_MAZE_LOBBY PASS separate playable native custom mode, actual preview paid builds, pause and five-wave victory, campaign exact")
	quit()
