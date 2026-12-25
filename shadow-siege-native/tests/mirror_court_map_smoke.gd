extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false)
	assert(scene.realm_preview_path(9).ends_with("crystal-abyss-painted.webp"))
	assert(scene.trial_preview_path(9,9).ends_with("mirror-court-painted.webp"))
	scene.show_training_hall();await process_frame
	assert(scene.training_hall_buttons[9].icon.resource_path.ends_with("mirror-court-painted.webp"))
	scene.training_hall_buttons[9].pressed.emit();await process_frame
	var f=scene.field;var b=scene.battle
	f.set_process(false)
	assert(scene.mirror_trial and f.mirror_court and f.backdrop_path==f.MIRROR_COURT_PATH and f.backdrop.get_size()==Vector2(1920,1536))
	assert(b.map.name=="Mirror Trial" and b.map.waves==1 and b.towers.size()==2 and "empress" in b.wave_queue(1))
	var art:Image=f.backdrop.get_image()
	if art.is_compressed():art.decompress()
	assert(art.get_pixel(12,12)!=art.get_pixel(960,768))
	assert(b.begin_wave())
	for i in range(1600):
		b.step(.025)
		if b.enemies.any(func(e):return e.type=="empress"):break
	assert(b.enemies.any(func(e):return e.type=="empress"))
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_MIRROR_COURT PASS original 1920px dedicated playable trial art, thumbnail, unchanged crystal abyss campaign, actual empress wave")
	quit()
