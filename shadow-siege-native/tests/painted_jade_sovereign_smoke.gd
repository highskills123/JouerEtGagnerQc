extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false)
	assert(not ResourceLoader.has_cached(scene.FIELD.JADE_SOVEREIGN_ART))
	scene.start(0);scene.field.set_process(false);await process_frame
	scene.field.prepare_enemy_wave(scene.battle.wave_queue(1))
	assert(not scene.field.jade_sovereign_art and not ResourceLoader.has_cached(scene.FIELD.JADE_SOVEREIGN_ART))
	scene.show_menu();await process_frame
	scene.start(8,true);scene.field.set_process(false);await process_frame
	var b=scene.battle;var f=scene.field
	assert(scene.jade_trial and not f.jade_sovereign_art)
	f.prewarm_enemy_step(.1)
	assert(f.jade_sovereign_art and f.jade_sovereign_art.get_size()==Vector2(896,896))
	var original:Texture2D=f.jade_sovereign_art
	var im:=original.get_image()
	if im.is_compressed():im.decompress()
	assert(im.detect_alpha()!=Image.ALPHA_NONE and im.get_pixel(0,0).a<.02)
	assert(f.enemy_texture("sovereign")==scene.enemy_portrait("sovereign") and "sovereign" in f.SHADOWED_ENEMIES)
	scene.launch.pressed.emit()
	for i in range(1600):
		b.step(.025)
		if b.enemies.any(func(e):return e.type=="sovereign"):break
	var jade:Dictionary={}
	for e in b.enemies:
		if e.type=="sovereign":jade=e;break
	assert(not jade.is_empty() and f.enemy_texture(jade.type)==original)
	b.hit(jade,jade.max_hp*.40,1.0,true);b.update_boss(jade,.01)
	assert(jade.jade_charge>0 and b.jade_rituals_broken==0)
	b.hit(jade,jade.max_hp*.10,1.0,true);b.update_boss(jade,.01)
	assert(jade.jade_charge==0 and b.jade_rituals_broken==1)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_PAINTED_JADE_SOVEREIGN PASS actual 896px original art/portrait, lazy Jade wave prewarm, real ritual counter unchanged")
	quit()
