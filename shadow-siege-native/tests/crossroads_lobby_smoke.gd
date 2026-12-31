extends SceneTree
func _initialize()->void:call_deferred("run")
func touch(l:SiegeCrossroadsLobby,at:Vector2i)->void:
	var e:=InputEventScreenTouch.new();e.position=l.arena.point(Vector2(at));e.index=0;e.pressed=true;l.arena._gui_input(e);e.pressed=false;l.arena._gui_input(e)
func best(b:SiegeCrossroadsBattle)->Vector2i:
	var high:float=-1;var at:=Vector2i(-1,-1)
	for y in range(b.board_extent().y):
		for x in range(b.board_extent().x):
			var p:=Vector2i(x,y)
			if b.path_cells.has(p) or b.blocked_cells.has(p) or not b.tower_at(p).is_empty():continue
			var score:float=0
			for route in b.corridors:
				for v in route:
					if Vector2(p).distance_to(Vector2(v))<=float(b.data.towers.spirit.range):score+=1
			if score>high:high=score;at=p
	return at
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var l:=SiegeCrossroadsLobby.new();l.setup(data);root.add_child(l);l.size=Vector2(720,1280);await process_frame;await process_frame
	var b:=l.battle;var view:=Rect2(Vector2.ZERO,Vector2(720,1280))
	assert(view.encloses(l.arena.get_global_rect()) and view.encloses(l.switch_button.get_global_rect()) and view.encloses(l.play_button.get_global_rect()) and not l.switch_button.disabled)
	assert(l.route_label.text.contains("NORTH ACTIVE") and l.solo_stats.shrine.meter.value==1.0)
	l.difficulty_button.pressed.emit();assert(l.battle.heroic and l.battle.lives==12);l.difficulty_button.pressed.emit();b=l.battle;await process_frame;await process_frame
	touch(l,Vector2i(3,10));assert(l.build_button.disabled and b.gold==900)
	l.switch_button.pressed.emit();assert(b.selected_route==1 and b.switch_charges==0 and l.switch_button.disabled and l.route_label.text.contains("SOUTH ACTIVE"))
	var test_cell:=best(b);touch(l,test_cell);assert(l.message_label.text.contains("NORTH") and l.message_label.text.contains("SOUTH"));var before:=b.gold;l.build_button.pressed.emit()
	assert(b.gold==before-125 and b.tower_at(test_cell).level==1)
	var upgrade_price:=b.upgrade_price(test_cell);before=b.gold;l.upgrade_button.pressed.emit()
	assert(b.gold==before-upgrade_price and b.tower_at(test_cell).level==2)
	var refund:=b.sell_value(test_cell);before=b.gold;l.sell_button.pressed.emit()
	assert(b.gold==before+refund and b.tower_at(test_cell).is_empty())
	var spells:=0
	for w in range(1,9):
		if w in [3,5] and not l.switch_button.disabled:l.switch_button.pressed.emit()
		while b.gold>=125 and b.towers.size()<b.guardian_capacity:
			touch(l,best(b));assert(not l.build_button.disabled);l.build_button.pressed.emit()
		l.play_button.pressed.emit();assert(b.phase=="wave" and l.switch_button.disabled)
		if w==1:
			l.pause_button.pressed.emit();var prior:=b.elapsed;l.advance(.25);assert(b.elapsed==prior);l.pause_button.pressed.emit()
		for i in range(16000):
			if not l.spell_button.disabled and b.enemies.size()>=2:
				l.spell_button.pressed.emit();touch(l,Vector2i(b.point(b.enemies[0]).round()))
				if b.skill_cd>0:spells+=1
			l.advance(1.0/30.0)
			if b.phase!="wave":break
		assert(b.phase in ["build","won"])
		assert(is_equal_approx(l.solo_stats.wave.meter.value,float(w)/8.0))
	assert(b.phase=="won" and b.switches_used==3 and l.message_label.text.contains("VICTORY") and b.lives==16 and spells>0)
	assert(l.record_saved and b.custom_recorded and not l.records.record_crossroads(b) and l.message_label.text.contains("Personal record saved"))
	var record:=l.records.get_record("crossroads:story")
	assert(record.wins==1 and record.best_waves==8 and record.best_lives==16 and record.best_switches==3 and l.records.get_record("crossroads:heroic").plays==0)
	assert(l.records.get_record("maze").plays==0 and l.records.get_record("draft:story").plays==0)
	var restored:=SiegeCustomRecords.new("user://crossroads-records-proof-restore.json")
	assert(restored.import_backup(l.records.export_backup()).ok and restored.records==l.records.records)
	var invalid:=restored.records.duplicate(true);invalid["crossroads:story"].best_switches=5
	assert(not SiegeCustomRecords.valid({"schema":1,"records":invalid}))
	l.play_button.pressed.emit();assert(l.battle.wave==0 and l.battle.switch_charges==1 and not l.record_saved)
	l.queue_free();await process_frame
	print("NATIVE_CROSSROADS_LOBBY PASS native full eight-wave victory, actual route switches and paid tower taps, pause and real spell, no blocked route edits")
	quit()
