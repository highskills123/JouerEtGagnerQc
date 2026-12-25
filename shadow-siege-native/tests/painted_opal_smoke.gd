extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	for i in range(23):assert(scene.campaign.record_win(i,15,15))
	scene.chosen_difficulty="nightmare"
	scene.show_realms();await process_frame
	assert(scene.realm_buttons[23].icon.resource_path.ends_with("opal-cathedral-painted.webp"))
	scene.realm_buttons[23].pressed.emit();await process_frame
	assert(scene.field.backdrop_path.ends_with("opal-cathedral-painted.webp") and scene.battle.map.name=="Opal Cathedral")
	var img:Image=scene.field.backdrop.get_image()
	if img.is_compressed():img.decompress()
	assert(img.get_width()==1920 and img.get_height()==1536 and img.get_pixel(25,25)!=img.get_pixel(960,760))
	assert(scene.battle.path.size()==scene.catalog.maps[23].path.size() and scene.battle.map.waves==44 and scene.battle.difficulty.name=="Nightmare")
	assert(scene.battle.begin_wave())
	scene.show_menu();scene.start(23,true);await process_frame
	assert(scene.opal_trial and scene.battle.map.name=="Opal Vanguard" and scene.field.backdrop_path.ends_with("opal-cathedral-painted.webp"))
	assert(scene.battle.begin_wave())
	print("NATIVE_PAINTED_OPAL PASS original HD gallery and battle field, unchanged 44-wave campaign and real Opal training")
	quit()
