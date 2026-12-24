extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.campaign.unlocked=2
	scene.show_realms();await process_frame
	assert(scene.realm_buttons[1].icon.resource_path.ends_with("moon-district-painted.webp"))
	scene.realm_buttons[1].pressed.emit();await process_frame
	assert(scene.field.backdrop_path.ends_with("moon-district-painted.webp") and scene.battle.map.name=="Moon District")
	var img:Image=scene.field.backdrop.get_image()
	if img.is_compressed():img.decompress()
	assert(img.get_width()==1920 and img.get_height()==1536 and img.get_pixel(25,25)!=img.get_pixel(480,380))
	assert(scene.field.route_geometry().size()==scene.catalog.maps[1].path.size() and scene.battle.map.waves==10)
	assert(scene.battle.place(Vector2i(0,2),"blade") and scene.battle.begin_wave())
	print("NATIVE_PAINTED_MOON_DISTRICT PASS new original texture actual gallery/battle and unchanged route")
	quit()
