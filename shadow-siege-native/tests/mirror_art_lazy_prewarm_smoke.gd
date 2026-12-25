extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false)
	for path in scene.FIELD.MIRROR_RUNTIME_ART.values():assert(not ResourceLoader.has_cached(path))
	scene.start(0);await process_frame;scene.field.set_process(false)
	var f=scene.field;var b=scene.battle
	assert(f.needed_mirror_art(b.wave_queue(1)).is_empty())
	f.prepare_enemy_wave(b.wave_queue(1))
	assert(f.mirror_art_cache.is_empty())
	for path in scene.FIELD.MIRROR_RUNTIME_ART.values():assert(not ResourceLoader.has_cached(path))
	scene.show_menu();await process_frame;scene.start(9,true);await process_frame;scene.field.set_process(false)
	f=scene.field;b=scene.battle
	var expected:Array[String]=f.needed_mirror_art(b.wave_queue(1))
	assert(expected.size()==5 and f.mirror_art_cache.is_empty())
	f.prewarm_enemy_step(.10)
	assert(f.mirror_art_cache.size()==1 and b.phase=="build")
	var first:Texture2D=f.mirror_art_cache[expected[0]]
	scene.launch.pressed.emit()
	assert(b.phase=="wave" and f.mirror_art_cache.size()==5 and f.missing_enemy_frames(b.wave_queue(1))==0)
	assert(f.mirror_art_cache[expected[0]]==first and f.enemy_texture("empress")==scene.enemy_portrait("empress"))
	assert(f.load_mirror_split_art()==f.mirror_art("mirror_split"))
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_MIRROR_ART_LAZY_PREWARM PASS zero premium mirror textures in fresh home/Sakura, incremental queue prewarm and actual launch completes five including summons")
	quit()
