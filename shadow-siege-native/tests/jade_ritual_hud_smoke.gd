extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(8,true);await process_frame;scene.field.set_process(false)
	var b=scene.battle
	assert(b.begin_wave())
	var jade:Dictionary={}
	for i in range(1600):
		b.step(.025)
		for e in b.enemies:
			if e.type=="sovereign":jade=e;break
		if not jade.is_empty():break
	assert(not jade.is_empty());scene.update_hud()
	var height:float=scene.boss_meter_row.get_combined_minimum_size().y
	assert(scene.boss_charge_meter.visible and not scene.boss_mirror_ward.visible)
	b.hit(jade,jade.max_hp*.40,1.0,true);b.update_boss(jade,.01);scene.update_hud()
	assert(scene.boss_special_meter_mode=="jade" and not scene.boss_charge_meter.visible and scene.boss_mirror_ward.visible)
	assert(scene.boss_mirror_segments[0].value==1.0 and scene.boss_mirror_segments[1].value==0.0)
	b.hit(jade,jade.max_hp*.04,1.0,true);b.update_boss(jade,1.3);scene.update_hud()
	assert(absf(scene.boss_mirror_segments[0].value-.5)<.01)
	assert(absf(scene.boss_mirror_segments[1].value-.5)<.01 and b.jade_rituals_broken==0)
	b.hit(jade,jade.max_hp*.05,1.0,true);b.update_boss(jade,.01);scene.update_hud()
	assert(b.jade_rituals_broken==1 and scene.boss_special_meter_mode.is_empty())
	assert(scene.boss_charge_meter.visible and not scene.boss_mirror_ward.visible and scene.boss_meter_row.get_combined_minimum_size().y==height)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_JADE_RITUAL_HUD PASS genuine live countdown and damage-to-interrupt meter, actual ritual break resets fixed slot")
	quit()
