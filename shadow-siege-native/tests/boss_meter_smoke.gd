extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(30,true);await process_frame
	var b=scene.battle
	assert(scene.boss_meter_row.modulate.a==0.0)
	assert(b.begin_wave())
	b.spawn("prismoracle")
	var e:Dictionary=b.enemies[0]
	scene.update_hud()
	assert(scene.boss_meter_row.modulate.a==1.0 and is_equal_approx(scene.boss_health_meter.value,1.0) and scene.boss_charge_meter.modulate.a==0.0)
	b.hit(e,e.max_hp*.26,1.0,true);b.update_boss(e,.01);scene.update_hud()
	assert(scene.boss_charge_meter.modulate.a==1.0 and is_equal_approx(scene.boss_charge_meter.value,1.0))
	assert(absf(scene.boss_health_meter.value-e.hp/e.max_hp)<0.002 and "PRISM WARD" in scene.boss_label.text)
	b.update_boss(e,1.4);scene.update_hud()
	assert(absf(scene.boss_charge_meter.value-.5)<.002)
	assert(b.cast(Vector2i(b.point(e).round())));scene.update_hud()
	assert(scene.boss_charge_meter.modulate.a==0.0)
	e.hp=0.0;scene.update_hud()
	assert(scene.boss_meter_row.modulate.a==0.0)
	print("NATIVE_BOSS_METER PASS live HP, charge countdown and interrupt, fixed native HUD slot")
	quit()
