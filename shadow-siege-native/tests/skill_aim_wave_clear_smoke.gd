extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame;scene.field.set_process(false)
	var b=scene.battle
	assert(b.place(Vector2i(8,2),"blade") and b.upgrade(Vector2i(8,2)))
	assert(b.move_hero(Vector2i(b.path[b.path.size()-3])) and b.begin_wave())
	for i in range(200):
		b.step(1.0/30.0)
		if not b.enemies.is_empty():break
	assert(scene.opening_skill_ready() and not b.enemies.is_empty())
	scene.skill_button.pressed.emit()
	assert(scene.mode=="skill" and scene.field.interaction_mode=="skill")
	var targets:Dictionary=b.skill_target_counts()
	var cell:=Vector2i(-1,-1)
	for c in targets:
		if int(targets[c])>0:cell=c;break
	assert(cell.x>=0)
	scene.field.set_skill_preview(cell)
	assert(scene.field.skill_preview_count()>0)
	# Let the real wave resolve with the hero and tower, without casting.
	for i in range(4000):
		b.step(1.0/30.0)
		if b.phase!="wave":break
	assert(b.phase=="build" and scene.mode=="build" and scene.field.interaction_mode=="build")
	assert(scene.field.skill_preview_cell==Vector2i(-1,-1))
	assert(scene.skill_button.disabled and not scene.skill_button.text.contains("CANCEL"))
	assert(scene.battle_hint().begins_with("4 •"))
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_SKILL_AIM_WAVE_CLEAR PASS real late defense, active aim automatically cancels on actual completed wave and coach returns to build")
	quit()
