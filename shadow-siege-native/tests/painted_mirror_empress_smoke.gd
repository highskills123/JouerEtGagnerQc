extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false)
	var portrait:Texture2D=scene.enemy_portrait("empress");var im:=portrait.get_image()
	assert(portrait.get_size()==Vector2(896,896))
	if im.is_compressed():im.decompress()
	assert(im.detect_alpha()!=Image.ALPHA_NONE and im.get_pixel(0,0).a<.02 and im.get_used_rect().has_area())
	scene.start(9,true);await process_frame;scene.field.set_process(false)
	var b=scene.battle;var f=scene.field
	assert(scene.mirror_trial and f.enemy_texture("empress")==portrait and "empress" in f.SHADOWED_ENEMIES)
	assert(b.begin_wave())
	for i in range(1600):
		b.step(.025)
		if b.enemies.any(func(e):return e.type=="empress"):break
	var empress:Dictionary={}
	for e in b.enemies:
		if e.type=="empress":empress=e;break
	assert(not empress.is_empty() and b.phase=="wave")
	b.hit(empress,empress.max_hp*.45,1.0,true);b.update_boss(empress,.01)
	assert(b.mirror_guards(empress).size()==2 and f.mirror_ward_visual(empress,b.mirror_guards(empress),50).count==2)
	assert(scene.enemy_portrait("empress")==f.enemy_texture("empress"))
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_PAINTED_MIRROR_EMPRESS PASS original transparent 896px boss portrait and actual Mirror Trial spawn, reflection ward unchanged")
	quit()
