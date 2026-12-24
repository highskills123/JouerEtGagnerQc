extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	for i in range(6):assert(scene.campaign.record_win(i,15,15))
	scene.chosen_difficulty="siege"
	scene.show_realms();await process_frame
	assert(scene.realm_buttons[6].icon.resource_path.ends_with("neon-harbor-painted.webp"))
	scene.realm_buttons[6].pressed.emit();await process_frame
	var b=scene.battle
	assert(scene.field.backdrop_path.ends_with("neon-harbor-painted.webp") and b.map.name=="Neon Harbor")
	var img:Image=scene.field.backdrop.get_image()
	if img.is_compressed():img.decompress()
	assert(img.get_width()==1920 and img.get_height()==1536 and img.get_pixel(25,25)!=img.get_pixel(480,380))
	assert(scene.field.route_geometry().size()==scene.catalog.maps[6].path.size() and b.map.waves==15)
	assert(b.alternate_path.size()>2 and b.blocked_cells.size()>0)
	assert(b.begin_wave())
	print("NATIVE_PAINTED_NEON PASS real realm and gallery art, untouched route and deployment")
	quit()
