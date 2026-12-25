extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false)
	assert(scene.realm_preview_path(8).ends_with("jade-labyrinth-painted.webp"))
	assert(scene.trial_preview_path(8,8).ends_with("jade-throne-painted.webp"))
	scene.show_training_hall();await process_frame
	assert(scene.training_hall_buttons[8].icon.resource_path.ends_with("jade-throne-painted.webp"))
	scene.training_hall_buttons[8].pressed.emit();await process_frame
	var f=scene.field;var b=scene.battle;f.set_process(false)
	assert(scene.jade_trial and f.jade_throne and f.backdrop_path==f.JADE_THRONE_PATH and f.backdrop.get_size()==Vector2(1920,1536))
	assert(b.map.name=="Jade Trial" and b.map.waves==1 and b.towers.size()==2 and "sovereign" in b.wave_queue(1))
	var im:Image=f.backdrop.get_image()
	if im.is_compressed():im.decompress()
	assert(im.get_pixel(12,12)!=im.get_pixel(960,768))
	assert(b.begin_wave())
	for i in range(1600):
		b.step(.025)
		if b.enemies.any(func(e):return e.type=="sovereign"):break
	assert(b.enemies.any(func(e):return e.type=="sovereign"))
	scene.show_menu();await process_frame;scene.campaign.unlocked=9;scene.start(8);await process_frame
	assert(not scene.field.jade_throne and scene.field.backdrop_path.ends_with("jade-labyrinth-painted.webp"))
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_JADE_THRONE PASS original dedicated 1920px Jade Trial arena and thumbnail, real Sovereign spawn, unchanged Jade Labyrinth campaign")
	quit()
