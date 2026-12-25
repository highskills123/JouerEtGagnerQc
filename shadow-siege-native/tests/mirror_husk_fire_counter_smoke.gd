extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(9,true);await process_frame;scene.field.set_process(false)
	var b=scene.battle;var f=scene.field
	assert(b.begin_wave())
	for i in range(1600):
		b.step(.025)
		if b.enemies.any(func(e):return e.type=="husk"):break
	var husk:Dictionary={}
	for e in b.enemies:
		if e.type=="husk":husk=e;break
	assert(not husk.is_empty() and not f.mirror_husk_counter_active(husk))
	assert("Burn Mirror Husk" in scene.training_hint())
	b.hit(husk,husk.max_hp*.70,1.0,true)
	assert(b.cast(Vector2i(b.point(husk).round())))
	b.step(.01)
	assert(b.husk_splits_prevented==1)
	assert(b.enemies.filter(func(e):return e.type=="splinter").is_empty())
	assert(b.attack_fx.filter(func(fx):return fx.kind=="mirror_split").is_empty())
	assert(b.attack_fx.filter(func(fx):return fx.kind=="mirror_split_prevented").size()==1)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_MIRROR_HUSK_FIRE_COUNTER PASS actual Dragon Slash prevents real split, distinct real amber fracture event and tactical hint")
	quit()
