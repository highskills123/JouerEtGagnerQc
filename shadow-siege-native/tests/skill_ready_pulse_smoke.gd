extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame
	var b=scene.battle;var f=scene.field
	assert(b.skill_ready_pulse==0.0 and b.skill_cd==0.0)
	assert(b.begin_wave());b.spawn("scout")
	assert(b.cast(Vector2i(b.path[0])) and b.skill_cd>0 and b.skill_ready_pulse==0.0)
	b.skill_cd=.05;b.hero_seal_time=1.0
	b.step(.1);assert(b.skill_cd>0 and b.skill_ready_pulse==0.0)
	b.hero_seal_time=0.0;b.step(.1)
	assert(b.skill_cd==0.0 and is_equal_approx(b.skill_ready_pulse,b.SKILL_READY_PULSE_TIME))
	scene.update_hud()
	assert(scene.skill_meter.value==1.0)
	assert(scene.skill_meter.get_theme_stylebox("fill").bg_color==Color("#ffe5a2"))
	var before:Array=f.visual_state_key()
	b.tick_fx(.1);assert(f.visual_state_key()!=before)
	b.tick_fx(.6);assert(b.skill_ready_pulse==0.0)
	scene.update_hud()
	assert(scene.skill_meter.get_theme_stylebox("fill").bg_color==Color(str(b.hero.color)))
	b.spawn("scout");assert(b.cast(Vector2i(b.path[0])) and b.skill_ready_pulse==0.0)
	print("NATIVE_SKILL_READY_PULSE PASS genuine cooldown crossing, seal, actual HUD and expiry")
	quit()
