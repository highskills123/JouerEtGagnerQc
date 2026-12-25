extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);assert(not ResourceLoader.has_cached(scene.FIELD.JADE_RITUAL_BREAK_ART))
	scene.start(8,true);scene.field.set_process(false);await process_frame
	var b=scene.battle;var f=scene.field
	for i in range(3):f.prewarm_enemy_step(.1)
	assert(f.jade_ritual_break_art and f.jade_ritual_break_art.get_size()==Vector2(768,768))
	var im:Image=f.jade_ritual_break_art.get_image()
	if im.is_compressed():im.decompress()
	assert(im.get_pixel(0,0).a<.02 and im.get_pixel(384,384).a<.05)
	assert(f.jade_ritual_break_extent(50,.1)>f.jade_ritual_break_extent(50,1.0))
	scene.launch.pressed.emit()
	var jade:Dictionary={}
	for i in range(1600):
		b.step(.025)
		for e in b.enemies:
			if e.type=="sovereign":jade=e;break
		if not jade.is_empty():break
	assert(not jade.is_empty())
	b.hit(jade,jade.max_hp*.40,1.0,true);b.update_boss(jade,.01)
	b.hit(jade,jade.max_hp*.10,1.0,true);b.update_boss(jade,.01)
	assert(b.jade_rituals_broken==1 and jade.jade_charge==0)
	var broken:Array=b.attack_fx.filter(func(fx):return fx.kind=="jade_ritual_break")
	assert(broken.size()==1 and broken[0].target.is_equal_approx(b.point(jade)))
	assert(b.attack_fx.filter(func(fx):return fx.kind=="jade_ritual_heal").is_empty())
	b.update_boss(jade,1.3);b.hit(jade,jade.max_hp*.25,1.0,true);b.update_boss(jade,.01)
	assert(jade.jade_charge==2.6 and jade.boss_phase==2)
	b.update_boss(jade,2.7)
	assert(b.attack_fx.filter(func(fx):return fx.kind=="jade_ritual_break").size()==1)
	assert(b.attack_fx.filter(func(fx):return fx.kind=="jade_ritual_heal").size()==1)
	assert(scene.combat_audio.KINDS.jade_ritual_break=="shield")
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_PAINTED_JADE_RITUAL_BREAK PASS original outward shatter only on actual 8% interruption, separate actual heal effect and prewarm")
	quit()
