extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame;scene.field.set_process(false)
	var b=scene.battle
	assert(scene.guided_opening)
	assert(b.place(Vector2i(1,1),"blade"));scene.launch.pressed.emit()
	assert("Wait for foes" in scene.battle_hint() and not scene.opening_skill_ready() and scene.skill_button.self_modulate==Color.WHITE)
	for i in range(200):
		b.step(.025)
		if not b.enemies.is_empty():break
	scene.update_hud();assert(scene.opening_skill_ready() and "Skill ready" in scene.title_label.text and scene.skill_button.self_modulate!=Color.WHITE)
	var cell:=Vector2i(b.point(b.enemies[0]).round())
	scene.skill_button.pressed.emit()
	assert(scene.mode=="skill" and not scene.opening_skill_ready())
	scene._tile(cell);assert(b.skill_cd>0.0 and scene.mode=="build")
	scene.update_hud();assert("recharging" in scene.title_label.text and scene.skill_button.self_modulate==Color.WHITE)
	assert(b.phase=="wave")
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_OPENING_SKILL_COACHING PASS first actual target arrival, truthful ready glow, real cast and cooldown, no modal")
	quit()
