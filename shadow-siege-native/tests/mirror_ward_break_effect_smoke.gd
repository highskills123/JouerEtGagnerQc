extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame;scene.field.set_process(false)
	var b=scene.battle;var f=scene.field
	assert(b.begin_wave());b.spawn("empress");var boss:Dictionary=b.enemies[-1]
	boss.progress=2.0;b.hit(boss,boss.max_hp*.48,1.0,true);b.update_boss(boss,.01)
	var guards:Array=b.mirror_guards(boss);assert(guards.size()==2)
	b.hit(guards[0],10000,1.0,true);b.update_boss(boss,.01)
	assert(not b.attack_fx.any(func(fx):return fx.kind=="mirror_ward_break"))
	b.hit(guards[1],10000,1.0,true);b.update_boss(boss,.01)
	var fx:Dictionary=b.attack_fx[-1]
	assert(fx.kind=="mirror_ward_break" and fx.target==b.point(boss) and boss.boss_phase==2)
	assert(f.mirror_ward_visual(boss,b.mirror_guards(boss),50).is_empty())
	for i in range(20):b.update_boss(boss,.01)
	assert(b.attack_fx.filter(func(e):return e.kind=="mirror_ward_break").size()==1)
	assert(f.mirror_ward_break_extent(50,.1)>f.mirror_ward_break_extent(50,.9))
	assert(f.MIRROR_WARD_SHATTER.get_image().get_pixel(256,256).a<.02)
	b.tick_fx(.7);assert(not b.attack_fx.any(func(e):return e.kind=="mirror_ward_break"))
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_MIRROR_WARD_BREAK PASS exactly one actual final-reflection event, genuine position, expanding original shatter and expiration")
	quit()
