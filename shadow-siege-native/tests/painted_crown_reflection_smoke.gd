extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false)
	var portrait:Texture2D=scene.enemy_portrait("reflection");var im:=portrait.get_image()
	assert(portrait.get_size()==Vector2(768,768) and portrait!=scene.enemy_portrait("empress"))
	if im.is_compressed():im.decompress()
	assert(im.detect_alpha()!=Image.ALPHA_NONE and im.get_pixel(0,0).a<.02 and im.get_used_rect().has_area())
	scene.start(9,true);await process_frame;scene.field.set_process(false)
	var b=scene.battle;var f=scene.field
	assert(scene.mirror_trial and f.enemy_texture("reflection")==portrait and "reflection" in f.SHADOWED_ENEMIES)
	assert(b.begin_wave())
	for i in range(1600):
		b.step(.025)
		if b.enemies.any(func(e):return e.type=="empress"):break
	var empress:Dictionary={}
	for e in b.enemies:
		if e.type=="empress":empress=e;break
	assert(not empress.is_empty() and b.phase=="wave")
	b.hit(empress,empress.max_hp*.45,1.0,true);b.update_boss(empress,.01)
	var guards:Array=b.mirror_guards(empress)
	assert(guards.size()==2 and guards[0].id!=guards[1].id and guards.all(func(e):return e.mirror_owner==empress.id and f.enemy_texture(e.type)==portrait))
	assert(f.mirror_ward_visual(empress,guards,50).count==2)
	b.hit(guards[0],guards[0].max_hp*2,1.0,true)
	b.update_boss(empress,.01)
	assert(b.mirror_guards(empress).size()==1)
	b.hit(guards[1],guards[1].max_hp*2,1.0,true);b.update_boss(empress,.01)
	assert(b.mirror_guards(empress).is_empty())
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_PAINTED_CROWN_REFLECTION PASS distinct real transparent 768px art for both owner-linked guards, actual ward shrinks and breaks")
	quit()
