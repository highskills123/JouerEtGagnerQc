extends SceneTree
func _initialize()->void:call_deferred("run")
func find_button(node:Node,caption:String)->Button:
	if node is Button and node.text.begins_with(caption):return node
	for c in node.get_children():
		var result:=find_button(c,caption)
		if result!=null:return result
	return null
func touch(l:SiegeCrossroadsLobby,p:Vector2i)->void:
	var e:=InputEventScreenTouch.new();e.position=l.arena.point(Vector2(p));e.index=0;e.pressed=true;l.arena._gui_input(e);e.pressed=false;l.arena._gui_input(e)
func buy(l:SiegeCrossroadsLobby,kind:String)->bool:
	var b:=l.battle
	l.roster_buttons[kind].pressed.emit()
	var at:=b.recommended_cell(kind)
	if at.x<0:return false
	var gold:=b.gold;var count:=b.towers.size()
	touch(l,at);assert(not l.build_button.disabled)
	l.build_button.pressed.emit();assert(b.gold==gold-int(b.data.towers[kind].cost) and b.towers.size()==count+1)
	return true
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
	var campaign:String=scene.campaign.export_backup()
	scene.home_modes.pressed.emit();await process_frame;find_button(scene,"CUSTOM GAMES").pressed.emit();await process_frame;find_button(scene,"SWITCHBACK SIEGE").pressed.emit();await process_frame;await process_frame
	var l:SiegeCrossroadsLobby=scene.crossroads_lobby;l.difficulty_button.pressed.emit();await process_frame;await process_frame
	var b:=l.battle;assert(b.heroic and not l.records.record_crossroads(b))
	var north_rush_seen:=false;var stale_wave_center:=Vector2.ZERO
	for w in range(1,9):
		if w in [1,4,7]:l.switch_button.pressed.emit()
		# Android uses only initially visible roster: Frost + Spirit.
		buy(l,"frost")
		while buy(l,"spirit"):pass
		await process_frame;await process_frame
		var target:=l.wave_touch_target()
		assert(not target.is_empty() and target.wave==w-1 and target.side==b.selected_route and target.count==b.towers.size() and target.gold==b.gold)
		if w==8:
			var selected:=b.tower_at(l.cell)
			assert(not selected.is_empty() and l.upgrade_button.get_global_rect().has_point(stale_wave_center) and not l.play_button.get_global_rect().has_point(stale_wave_center))
			var old_gold:=b.gold;var level:=int(selected.level)
			var click:=InputEventMouseButton.new();click.button_index=MOUSE_BUTTON_LEFT;click.position=target.center;click.global_position=target.center;click.pressed=true
			root.push_input(click,true);click.pressed=false;root.push_input(click,true);await process_frame
			assert(b.phase=="wave" and b.gold==old_gold and b.tower_at(l.cell).level==level)
		else:l.play_button.pressed.emit()
		if w==7:
			await process_frame;await process_frame
			stale_wave_center=l.play_button.get_global_rect().get_center()
		for tick in range(20000):
			l.advance(1.0/30.0)
			if b.selected_route==0:
				for enemy in b.enemies:
					if is_equal_approx(b.path_speed_multiplier(enemy),b.HEROIC_RUSH_FACTOR):north_rush_seen=true
			if b.phase!="wave":break
		print("CROSSROADS_ANDROID_PLAN ",w," side ",b.launched_routes[-1]," shrine ",b.lives," gold ",b.gold," guardians ",b.towers.size()," kills ",b.kills)
		assert(b.phase in ["build","won"])
	assert(b.phase=="won" and b.switches_used==3 and l.record_saved and b.lives==12 and b.towers.size()==24 and b.kills==80 and b.launched_routes.has(0) and b.launched_routes.has(1))
	assert(north_rush_seen);print("CROSSROADS_ANDROID_RUSH_ACTUAL ",north_rush_seen)
	var saved:=l.records.get_record("crossroads:heroic");assert(saved.wins==1 and saved.best_switches==3 and saved.best_waves==8)
	scene.handle_native_back();await process_frame;await process_frame
	assert(scene.custom_games_open and find_button(scene,"SWITCHBACK SIEGE").text.contains("Best 8/8"))
	find_button(scene,"PERSONAL BESTS").pressed.emit();await process_frame;await process_frame
	assert(scene.custom_journal.caption("crossroads:heroic").contains("HEROIC") and scene.custom_journal.row_labels.any(func(row):return row.text.contains("Most route switches: 3") and row.text.contains("8/8 waves")))
	assert(scene.campaign.export_backup()==campaign)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame
	print("NATIVE_CROSSROADS_ANDROID_PLAN PASS true main arcade Heroic no-spell plan, full win and actual independent personal best")
	quit()
