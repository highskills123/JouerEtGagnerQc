extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(8,true);await process_frame;scene.field.set_process(false)
	var b=scene.battle;var f=scene.field
	assert("jade_charge" in f.needed_enemy_families(b.wave_queue(1)) and scene.enemy_preview_family("sovereign")=="jade_charge")
	scene.launch.pressed.emit()
	var jade:Dictionary={}
	for i in range(1600):
		b.step(.025)
		for e in b.enemies:
			if e.type=="sovereign":jade=e;break
		if not jade.is_empty():break
	assert(not jade.is_empty() and f.jade_ritual_pose(jade)==-1)
	b.hit(jade,jade.max_hp*.40,1.0,true);b.update_boss(jade,.01)
	assert(jade.jade_charge==2.6)
	var frames:Dictionary={};var hashes:Dictionary={}
	for i in range(4):
		var pose:int=f.jade_ritual_pose(jade);assert(pose==i)
		var art:Texture2D=f.jade_ritual_texture(jade)
		assert(art.get_size()==Vector2(768,768) and art.resource_path.ends_with("jade-sovereign-ritual-%d.webp" % i))
		frames[i]=true
		var im:=art.get_image()
		if im.is_compressed():im.decompress()
		hashes[hash(im.get_data())]=true
		if i<3:b.update_boss(jade,.66)
	assert(frames.size()==4 and hashes.size()==4)
	b.hit(jade,jade.max_hp*.10,1.0,true);b.update_boss(jade,.01)
	assert(jade.jade_charge==0 and f.jade_ritual_pose(jade)==-1 and f.jade_ritual_texture(jade)==f.load_jade_sovereign_art())
	assert(b.jade_rituals_broken==1)
	b.update_boss(jade,1.3)
	b.hit(jade,jade.max_hp*.25,1.0,true);b.update_boss(jade,.01)
	assert(jade.jade_charge==2.6 and jade.boss_phase==2)
	var before:float=jade.hp
	b.update_boss(jade,2.7)
	assert(jade.jade_charge==0 and jade.hp>before and f.jade_ritual_pose(jade)==-1 and b.jade_rituals_broken==1)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_JADE_RITUAL_ANIMATION PASS actual timer four distinct painted poses, true ritual interruption and heal return to idle")
	quit()
