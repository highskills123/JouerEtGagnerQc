extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame
	scene.home_modes.pressed.emit();await process_frame
	if not scene.mode_extras_open:scene.mode_extras_button.pressed.emit();await process_frame;await process_frame
	scene.home_training[1].pressed.emit();await process_frame
	assert(scene.mirror_trial and scene.field.backdrop_path.ends_with("mirror-court-painted.webp"))
	var image:Image=scene.field.backdrop.get_image()
	if image.is_compressed():image.decompress()
	assert(image.get_width()==1920 and image.get_height()==1536 and image.get_pixel(20,20)!=image.get_pixel(400,300))
	assert(scene.field.route_geometry().size()==scene.catalog.maps[9].path.size())
	assert(scene.battle.towers.size()==2 and scene.battle.begin_wave())
	scene.show_menu();await process_frame
	scene.campaign.unlocked=10
	scene.start(9);await process_frame
	assert(not scene.training and scene.field.backdrop_path.ends_with("crystal-abyss-painted.webp"))
	scene.show_menu();await process_frame
	scene.start(0);await process_frame
	assert(scene.field.backdrop_path.ends_with("sakura-gate-painted.webp"))
	print("NATIVE_PAINTED_CRYSTAL PASS distinct Mirror Court and Crystal Abyss campaign terrain; Sakura unaffected")
	quit()
