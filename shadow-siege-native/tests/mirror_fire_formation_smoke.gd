extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(9,true);await process_frame;scene.field.set_process(false)
	var b=scene.battle
	assert(b.guardian_available("flame"))
	scene.roster_buttons.flame.pressed.emit()
	assert(b.selected_type=="flame")
	for cell in [Vector2i(1,3),Vector2i(2,2),Vector2i(3,5)]:
		scene._tile(cell);assert(b.tower_at(cell).type=="flame")
	assert(b.begin_wave())
	var gait:Dictionary={}
	var split:=false;var prevented:=false
	for i in range(4500):
		for e in b.enemies:
			if e.type=="husk" and e.hp>0:gait[scene.field.enemy_walk_frame(e)]=true
		for fx in b.attack_fx:
			if fx.kind=="mirror_split":split=true
			if fx.kind=="mirror_split_prevented":prevented=true
		b.step(1.0/30.0)
		if b.phase!="wave":break
	assert(gait.size()==4 and prevented and not split and b.husk_splits_prevented==1)
	assert(b.phase=="won" and b.lives==9 and b.reflections_defeated==1 and b.reflections_escaped==1)
	# Fire counters the real Husk but this formation is insufficient for
	# perfect queen mastery, so Android uses a second seven-Spirit run.
	assert(b.mirror_defeated==0)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_MIRROR_FIRE_FORMATION PASS actual UI-selected three Flame towers suppress real split, four walk frames; not a perfect trial")
	quit()
