extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"));var l:=SiegeVanguardLobby.new();l.setup(data);root.add_child(l);l.size=Vector2(720,1280);await process_frame;await process_frame
	assert(l.party_size==1 and l.arena_variant=="classic" and l.map_preview.extent==Vector2i(21,13) and not l.private_button.disabled)
	l.variant_buttons[SiegeVanguardBoard.PORTRAIT_DUEL].pressed.emit();await process_frame;await process_frame
	assert(l.map_preview.extent==Vector2i(13,17) and l.map_preview.route_cells()==33 and not l.private_button.disabled and l.map_caption.text.contains("33") and l.map_preview.art.resource_path==SiegeVanguardTerrain.PORTRAIT_DUEL_ART)
	var view:=Rect2(Vector2.ZERO,Vector2(720,1280))
	assert(view.encloses(l.map_preview.get_global_rect()) and view.encloses(l.play_button.get_global_rect()) and view.encloses(l.variant_row.get_global_rect()))
	l.play_button.pressed.emit();l.set_process(false);await process_frame;await process_frame
	assert(l.arena.extent==Vector2i(13,17) and l.arena.terrain.art.resource_path==SiegeVanguardTerrain.PORTRAIT_DUEL_ART and l.arena.terrain.art.get_size()==Vector2(1170,1530) and view.encloses(l.arena.get_global_rect()) and view.encloses(l.ready_button.get_global_rect()))
	var a:=l.arena
	var map_fraction:float=a.board_rect.size.y/a.size.y
	assert(map_fraction>.9)
	for pair in [[6,"bulwark"],[8,"ranger"],[10,"arcanist"],[12,"vanguard"]]:
		var p:Array=a.geometry.routes[0][pair[0]];var cell:=Vector2i(int(p[0]),int(p[1]))
		l.roster_buttons[pair[1]].pressed.emit();a.cell_pressed.emit(cell);l.recruit_button.pressed.emit()
	assert(l.current_frame().vanguard.owned==4 and l.current_frame().gold==75)
	l.worker_button.pressed.emit();l.ready_button.pressed.emit()
	var sent:=false;var planned:=-1;var m:=l.practice.game;var b:=m.boards[0] as SiegeVanguardBoard
	for tick in range(30000):
		if m.finished:break
		if m.phase=="build" and b.wave>0 and planned!=b.wave:
			planned=b.wave
			if m.embers[0]>=110:sent=l.practice.human("send",{"kind":"armor","gate":0}) or sent
			for slot in [14,16,18,20]:
				if b.seat_gold[0]>=100 and b.fighter_count(0)<8 and b.fighter_in_slot(0,slot).is_empty():assert(l.practice.human("recruit",{"slot":slot,"kind":"vanguard"}))
			l.advance(1.0/30.0);l.ready_button.pressed.emit()
		l.advance(1.0/30.0)
	assert(m.finished and m.score(b)[0]==6 and sent and l.practice.record_saved)
	l.ready_button.pressed.emit();await process_frame
	assert(l.map_preview.variant==SiegeVanguardBoard.PORTRAIT_DUEL and l.variant_row.visible)
	l.size_buttons[2].pressed.emit();await process_frame
	assert(l.arena_variant=="classic" and l.map_preview.extent==Vector2i(27,27) and not l.variant_row.visible and not l.private_button.disabled)
	print("NATIVE_VANGUARD_PORTRAIT_LOBBY PASS true native selection, 33 route cells, 90%+ field height, real paid recruits and six waves, classic and team options retained")
	l.queue_free();await process_frame;quit()
