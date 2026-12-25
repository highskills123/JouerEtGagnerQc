extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.campaign.unlocked=15
	scene.show_realms();await process_frame
	assert(scene.realm_buttons[14].icon.resource_path.ends_with("celestial-archive-painted.webp"))
	scene.realm_buttons[14].pressed.emit();await process_frame
	assert(scene.field.backdrop_path.ends_with("celestial-archive-painted.webp") and scene.battle.map.name=="Celestial Archive")
	var img:Image=scene.field.backdrop.get_image()
	if img.is_compressed():img.decompress()
	assert(img.get_width()==1920 and img.get_height()==1536 and img.get_pixel(25,25)!=img.get_pixel(960,760))
	assert(scene.field.route_geometry().size()==scene.catalog.maps[14].path.size() and scene.battle.map.waves==26)
	scene.start(25,true);await process_frame
	assert(scene.archive_trial and scene.field.backdrop_path.ends_with("celestial-archive-painted.webp") and scene.battle.hero_id=="ren")
	assert(scene.battle.begin_wave())
	print("NATIVE_PAINTED_ARCHIVE PASS campaign gallery, terrain, fixed Archive Trial and wave")
	quit()
