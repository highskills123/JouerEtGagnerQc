extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	for i in range(24):assert(scene.campaign.record_win(i,15,15))
	scene.chosen_difficulty="nightmare"
	scene.show_realms();await process_frame
	assert(scene.realm_buttons[24].icon.resource_path.ends_with("threefold-citadel-painted.webp"))
	scene.realm_buttons[24].pressed.emit();await process_frame
	assert(scene.field.backdrop_path.ends_with("threefold-citadel-painted.webp") and scene.battle.map.name=="Threefold Citadel")
	var img:Image=scene.field.backdrop.get_image()
	if img.is_compressed():img.decompress()
	assert(img.get_width()==1920 and img.get_height()==1536 and img.get_pixel(25,25)!=img.get_pixel(960,760))
	assert(scene.battle.path.size()==33 and scene.battle.map.waves==46 and scene.battle.difficulty.name=="Nightmare")
	assert(scene.battle.place(Vector2i(2,4),"spirit"))
	assert(scene.battle.begin_wave() and scene.battle.wave==1)
	print("NATIVE_PAINTED_THREEFOLD PASS original HD final citadel preview and field, unchanged 46-wave Nightmare challenge")
	quit()
