extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	assert(scene.skill_button.icon==scene.hero_portrait("akira") and scene.skill_meter.value==0)
	assert(scene.skill_button.size.y>=72 and scene.field.size.y>=580)
	var b=scene.battle;b.begin_wave();b.spawn("scout")
	assert(scene.skill_meter.value==1.0)
	assert(b.cast(Vector2i(0,2)));scene.update_hud()
	assert(scene.skill_meter.value==0 and scene.skill_button.disabled)
	b.queue.clear();b.step(1.0);scene.update_hud()
	assert(scene.skill_meter.value>0 and scene.skill_meter.value<1)
	b.hero_seal_time=4.0;scene.update_hud()
	assert(scene.skill_meter.get_theme_stylebox("fill").bg_color==Color("#cfd4ff"))
	assert(scene.skill_meter.mouse_filter==Control.MOUSE_FILTER_IGNORE)
	print("NATIVE_SKILL_METER PASS portrait, real cooldown and seal color, touch safe")
	quit()
