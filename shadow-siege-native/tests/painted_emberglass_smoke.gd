extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.campaign.unlocked=17
	scene.show_realms();await process_frame
	assert(scene.realm_buttons[16].icon.resource_path.ends_with("emberglass-palace-painted.webp"))
	scene.realm_buttons[16].pressed.emit();await process_frame
	assert(scene.field.backdrop_path.ends_with("emberglass-palace-painted.webp") and scene.battle.map.name=="Emberglass Palace")
	var img:Image=scene.field.backdrop.get_image()
	if img.is_compressed():img.decompress()
	assert(img.get_width()==1920 and img.get_height()==1536 and img.get_pixel(25,25)!=img.get_pixel(960,760))
	assert(scene.field.route_geometry().size()==scene.catalog.maps[16].path.size() and scene.battle.map.waves==30)
	scene.show_menu();await process_frame
	scene.home_modes.pressed.emit();await process_frame
	if not scene.mode_extras_open:scene.mode_extras_button.pressed.emit();await process_frame;await process_frame
	scene.home_training[0].pressed.emit();await process_frame
	assert(scene.emberglass_trial and scene.field.backdrop_path.ends_with("emberglass-palace-painted.webp") and scene.battle.hero_id=="akira")
	assert(scene.battle.begin_wave())
	print("NATIVE_PAINTED_EMBERGLASS PASS actual campaign gallery, 30-wave route, featured living trial with Akira")
	quit()
