extends SceneTree
func _initialize()->void:call_deferred("run")
func tap(l:SiegeVanguardLobby,slot:int)->void:
	var point:Array=l.arena.geometry.routes[0][slot];var e:=InputEventScreenTouch.new();e.index=0;e.pressed=true;e.position=l.arena.point(Vector2(float(point[0]),float(point[1])));l.arena._gui_input(e);e.pressed=false;l.arena._gui_input(e)
func play(l:SiegeVanguardLobby,n:int)->void:
	l.size_buttons[n].pressed.emit();l.play_button.pressed.emit();await process_frame;await process_frame
	var m:=l.practice.game;var b:=m.boards[0] as SiegeVanguardBoard;var view:=Rect2(Vector2.ZERO,Vector2(720,1280))
	assert(m.team_size==n and view.encloses(l.arena.get_global_rect()) and view.encloses(l.worker_button.get_global_rect()) and view.encloses(l.ready_button.get_global_rect()))
	for pair in [[6,"bulwark"],[8,"ranger"],[10,"arcanist"],[12,"vanguard"]]:
		l.roster_buttons[pair[1]].pressed.emit();tap(l,pair[0]);assert(not l.recruit_button.disabled);l.recruit_button.pressed.emit()
	assert(b.fighter_count(0)==4 and b.seat_gold[0]==75)
	l.worker_button.pressed.emit();assert(m.workers[0]==1 and b.seat_gold[0]==15)
	l.ready_button.pressed.emit()
	var sent:=false;var planned:=-1
	for tick in range(26000):
		if m.finished:break
		if m.phase=="build" and b.wave>0 and planned!=b.wave:
			planned=b.wave
			l.raids_button.pressed.emit();await process_frame
			if not l.send_buttons.armor.disabled:l.send_buttons.armor.pressed.emit();sent=true
			l.raids_button.pressed.emit()
			for slot in [14,16,18,20]:
				if slot in b.formation_slots(0) and b.fighter_in_slot(0,slot).is_empty() and b.seat_gold[0]>=100 and b.fighter_count(0)<b.ROSTER_CAP:
					l.roster_buttons.vanguard.pressed.emit();tap(l,slot);l.recruit_button.pressed.emit()
			l.advance(1.0/30.0);await process_frame;await process_frame
			var target:=l.ready_touch_target()
			assert(not target.is_empty() and target.wave==b.wave and target.gold==b.seat_gold[0] and target.owned==b.fighter_count(0))
			var click:=InputEventMouseButton.new();click.button_index=MOUSE_BUTTON_LEFT;click.position=target.center;click.global_position=target.center;click.pressed=true
			root.push_input(click,true);click.pressed=false;root.push_input(click,true)
			assert(m.ready.has(0))
		l.advance(1.0/30.0)
	assert(m.finished and sent and b.fighter_hits>0 and l.message_label.text.contains("combat") and l.stats.wave.meter.value==1.0)
	assert(l.team_label.text.contains("rival AI") and m.result.team_size==n)
	assert(l.practice.record_saved and not l.practice.records.record_vanguard(l.practice) and not l.practice.records.record_team(m))
	assert(l.score_label.text.contains("TIME TIEBREAK • YOU %.1fs • RIVAL %.1fs"%[float(m.result.team_combat_ticks[0])/30.0,float(m.result.team_combat_ticks[1])/30.0]))
	var rec:=l.practice.records.get_record("vanguard:%d"%n)
	assert(rec.plays==1 and rec.best_waves==6 and rec.best_lives==n*10)
	assert(l.practice.records.get_record("wars:economy:4").plays==0)
	print("VANGUARD_UI_REAL ",n," ",m.result)
	l.ready_button.pressed.emit();await process_frame;assert(l.practice==null)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var l:=SiegeVanguardLobby.new();l.setup(data);root.add_child(l);l.size=Vector2(720,1280);await process_frame
	await play(l,1);await play(l,4)
	l.queue_free();await process_frame
	print("NATIVE_VANGUARD_LOBBY PASS actual 1v1 and 4v4 native offline recruit, worker, send, ready, shared fighter combat and authoritative result")
	quit()
