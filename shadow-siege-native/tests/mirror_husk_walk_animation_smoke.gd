extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(9,true);await process_frame;scene.field.set_process(false)
	var b=scene.battle;var f=scene.field
	assert("husk" in f.needed_enemy_families(b.wave_queue(1)) and scene.enemy_preview_family("husk")=="husk")
	assert(b.begin_wave())
	var frames:Dictionary={}
	var hashes:Dictionary={}
	for i in range(1600):
		b.step(.025)
		for e in b.enemies:
			if e.type=="husk":
				var frame:int=f.enemy_walk_frame(e)
				if not frames.has(frame):
					var art:Texture2D=f.enemy_walk_texture(e)
					assert(art.get_size()==Vector2(768,768) and art.resource_path.ends_with("mirror-husk-walk-%d.webp" % frame))
					frames[frame]=true
					var im:=art.get_image()
					if im.is_compressed():im.decompress()
					hashes[hash(im.get_data())]=true
		if frames.size()==4:break
	assert(frames.size()==4 and hashes.size()==4)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_MIRROR_HUSK_WALK PASS original four distinct 768px gait frames from actual monster path movement, same Codex animation family")
	quit()
