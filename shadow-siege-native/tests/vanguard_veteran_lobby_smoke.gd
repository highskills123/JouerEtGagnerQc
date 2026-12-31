extends SceneTree
func _initialize()->void:call_deferred("run")
func tap_slot(l:SiegeVanguardLobby,slot:int)->void:
	var raw:Array=l.arena.geometry.routes[0][slot]
	l.arena.cell_pressed.emit(Vector2i(int(raw[0]),int(raw[1])))
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var l:=SiegeVanguardLobby.new();l.setup(data);root.add_child(l);l.size=Vector2(720,1280);await process_frame
	var view:=Rect2(Vector2.ZERO,Vector2(720,1280))
	assert(l.difficulty=="standard" and l.difficulty_buttons.standard.button_pressed)
	l.variant_buttons[SiegeVanguardBoard.PORTRAIT_DUEL].pressed.emit()
	l.difficulty_buttons.veteran.pressed.emit();await process_frame;await process_frame
	assert(l.difficulty=="veteran" and l.difficulty_buttons.veteran.button_pressed and l.play_button.text.contains("VETERAN"))
	assert(view.encloses(l.difficulty_buttons.veteran.get_global_rect()) and view.encloses(l.play_button.get_global_rect()))
	l.play_button.pressed.emit();await process_frame;await process_frame
	assert(l.practice.difficulty=="veteran" and l.arena.geometry.arena_variant==SiegeVanguardBoard.PORTRAIT_DUEL)
	for pair in [[6,"bulwark"],[8,"ranger"],[10,"arcanist"],[12,"vanguard"]]:
		l.roster_buttons[pair[1]].pressed.emit();tap_slot(l,pair[0]);assert(not l.recruit_button.disabled);l.recruit_button.pressed.emit()
	assert(l.current_frame().gold==75)
	l.worker_button.pressed.emit();l.ready_button.pressed.emit()
	var practice:=l.practice
	practice.records=SiegeCustomRecords.new("user://vanguard-veteran-ui-record.json")
	for step in range(60000):
		if practice.game.finished:break
		if practice.game.phase=="build" and not practice.game.ready.has(0):
			# Use real legal purchases, via the native role and slot controls.
			for slot in [14,16,18,20]:
				if practice.game.boards[0].fighter_count(0)<8 and practice.game.boards[0].seat_gold[0]>=100 and practice.game.boards[0].fighter_in_slot(0,slot).is_empty():
					l.roster_buttons.vanguard.pressed.emit();tap_slot(l,slot);l.recruit_button.pressed.emit()
			l.ready_button.pressed.emit()
		l.advance(1.0/30.0)
	assert(practice.game.finished and practice.record_saved and int(practice.game.result.team_scores[0][0])==6)
	assert(practice.records.get_record("vanguard:1:emerald-stair:veteran").plays==1 and practice.records.get_record("vanguard:1:emerald-stair").plays==0)
	assert(l.debrief_text().contains("OFFLINE VETERAN") and l.debrief_text().contains("UNRANKED"))
	l.ready_button.pressed.emit();assert(l.practice==null and l.difficulty=="veteran")
	l.difficulty_buttons.standard.pressed.emit();assert(l.difficulty=="standard")
	l.queue_free();await process_frame
	print("VANGUARD VETERAN UI PASS reachable mobile difficulty, actual legal six-wave offline game, veteran-only personal record and true summary, standard restored")
	quit()
