extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;scene.set_process(false)
	var old:String=scene.campaign.export_backup()
	scene.show_ranked_lobby();await process_frame;await process_frame
	var lobby:SiegeRankedLobby=scene.ranked_lobby;lobby.set_process(false)
	lobby.practice_two_button.pressed.emit();await process_frame;await process_frame
	assert(lobby.practice_level_button.text.contains("STANDARD AI"))
	assert(lobby.practice_record_labels[SiegeRankedDuel.RULESET].text.contains("UNPLAYED"))
	lobby.practice_level_button.pressed.emit()
	assert(lobby.practice_bot_level=="veteran" and lobby.practice_level_button.text.contains("VETERAN AI"))
	lobby.practice_map_buttons[SiegeRankedDuel.RULESET].pressed.emit();await process_frame;await process_frame
	assert(lobby.in_match and lobby.battle_state().bot_level=="veteran")
	for cell in [Vector2i(1,3),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4)]:
		lobby.roster.spirit.pressed.emit()
		var touch:=InputEventScreenTouch.new();touch.pressed=true;touch.position=lobby.arena.point(Vector2(cell))
		lobby.arena._gui_input(touch);touch.pressed=false;lobby.arena._gui_input(touch);lobby.advance_team_practice(1.0/30.0)
	assert(lobby.practice_formation_badge.text=="FORMATION\n1 / 4" and lobby.get_viewport_rect().encloses(lobby.practice_formation_badge.get_global_rect()))
	lobby.ready_button.pressed.emit()
	for i in range(1400):
		lobby.advance_team_practice(.25)
		if not lobby.in_match:break
		if lobby.team_practice.game.board_for(0).phase=="build":lobby.ready_button.pressed.emit()
		if i%30==0:await process_frame
	assert(lobby.team_practice_result_open and lobby.team_practice.accepted_bot_casts.size()==3)
	assert(lobby.team_practice.game.winner==1)
	var result_art:TextureRect=lobby.layout.get_node("PracticeResultArt")
	assert(result_art.texture.resource_path.ends_with("pvp-team-regroup-painted.webp") and result_art.texture.get_size()==Vector2(1536,512))
	assert(lobby.get_viewport_rect().encloses(result_art.get_global_rect()))
	var row:Dictionary=lobby.practice_record.get_record(2,SiegeRankedDuel.RULESET,"veteran")
	assert(row.plays==1 and lobby.team_practice.recorded)
	var rec_label:Label=lobby.layout.get_node("PracticeResultRecord")
	assert(rec_label.text.contains("NEW PERSONAL BEST") and lobby.get_viewport_rect().encloses(rec_label.get_global_rect()))
	assert(lobby.practice_record.get_record(2,SiegeRankedDuel.RULESET,"standard").plays==0)
	var replay:Button=null
	var labeled:=false
	for child in lobby.layout.get_children():
		if child is Label and child.text.contains("VETERAN AI"):labeled=true
		if child is Button and child.text=="PLAY AGAIN":replay=child
	assert(labeled and replay!=null and replay.is_visible_in_tree())
	replay.pressed.emit();await process_frame;await process_frame
	assert(lobby.in_match and lobby.team_practice.bot_level=="veteran" and lobby.team_practice.game.ruleset==SiegeRankedDuel.RULESET and lobby.team_practice.seed==1 and lobby.battle_state().practice_variant==2)
	assert(lobby.practice_formation_badge.text=="FORMATION\n2 / 4" and lobby.get_viewport_rect().encloses(lobby.practice_formation_badge.get_global_rect()))
	assert(lobby.team_practice.accepted_bot_casts.is_empty() and lobby.team_practice.game.board_for(0).gold==720)
	lobby.request_leave();lobby.leave_dialog.confirmed.emit();await process_frame
	assert(lobby.team_practice==null and not lobby.in_match and scene.campaign.export_backup()==old)
	assert(lobby.practice_record.get_record(2,SiegeRankedDuel.RULESET,"veteran").plays==1)
	lobby.practice_two_button.pressed.emit();await process_frame;await process_frame
	assert(lobby.practice_record_labels[SiegeRankedDuel.RULESET].text.contains("UNPLAYED"))
	lobby.practice_level_button.pressed.emit();await process_frame
	assert(lobby.practice_record_labels[SiegeRankedDuel.RULESET].text.contains("BEST"))
	for node in lobby.practice_record_labels.values():assert(lobby.get_viewport_rect().encloses(node.get_global_rect()))
	lobby.request_leave();await process_frame
	assert(lobby.client.identity.is_empty() and lobby.client.ws==null)
	scene.queue_free();await process_frame
	print("NATIVE_VETERAN_PRACTICE_UI PASS selectable actual expert bots, visible result and replay retains mode without online rank")
	quit()
