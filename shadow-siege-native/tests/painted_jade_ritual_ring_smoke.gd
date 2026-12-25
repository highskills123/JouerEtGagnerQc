extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);assert(not ResourceLoader.has_cached(scene.FIELD.JADE_RITUAL_RING_ART))
	scene.start(8,true);await process_frame;scene.field.set_process(false)
	var b=scene.battle;var f=scene.field
	f.prewarm_enemy_step(.1);assert(f.jade_sovereign_art and not f.jade_ritual_ring_art)
	f.prewarm_enemy_step(.1);assert(f.jade_ritual_ring_art and f.jade_ritual_ring_art.get_size()==Vector2(768,768))
	var im:Image=f.jade_ritual_ring_art.get_image()
	if im.is_compressed():im.decompress()
	assert(im.get_pixel(384,384).a<.05 and im.get_pixel(0,0).a<.02)
	scene.launch.pressed.emit()
	var jade:Dictionary={}
	for i in range(1600):
		b.step(.025)
		for e in b.enemies:
			if e.type=="sovereign":jade=e;break
		if not jade.is_empty():break
	assert(not jade.is_empty() and f.jade_ritual_ring_parameters(jade,50).is_empty())
	b.hit(jade,jade.max_hp*.40,1.0,true);b.update_boss(jade,.01)
	var early:Dictionary=f.jade_ritual_ring_parameters(jade,50)
	assert(early.position.is_equal_approx(f.center(b.point(jade))))
	b.update_boss(jade,1.3)
	var late:Dictionary=f.jade_ritual_ring_parameters(jade,50)
	assert(late.extent>early.extent and late.alpha>early.alpha and late.angle>early.angle)
	var before:float=jade.hp
	b.update_boss(jade,1.4)
	assert(is_equal_approx(jade.hp,before+jade.max_hp*.12) and f.jade_ritual_ring_parameters(jade,50).is_empty())
	var heal:Array=b.attack_fx.filter(func(fx):return fx.kind=="jade_ritual_heal")
	assert(heal.size()==1 and heal[0].target.is_equal_approx(b.point(jade)))
	assert(scene.combat_audio.KINDS.jade_ritual_heal=="spell")
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_PAINTED_JADE_RITUAL_RING PASS actual growing charge ring and successful real +12% heal effect, transparent center, prewarm")
	quit()
