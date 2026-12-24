extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.campaign.unlocked=4
	scene.show_realms();await process_frame
	assert(scene.realm_buttons[3].icon.resource_path.ends_with("frozen-peaks-painted.webp"))
	scene.realm_buttons[3].pressed.emit();await process_frame
	var b=scene.battle
	assert(scene.field.backdrop_path.ends_with("frozen-peaks-painted.webp") and b.map.name=="Frozen Peaks")
	var img:Image=scene.field.backdrop.get_image()
	if img.is_compressed():img.decompress()
	assert(img.get_width()==1920 and img.get_height()==1536 and img.get_pixel(25,25)!=img.get_pixel(480,380))
	assert(scene.field.route_geometry().size()==scene.catalog.maps[3].path.size() and b.map.waves==12)
	assert(b.place(Vector2i(1,2),"blade") and b.begin_wave())
	print("NATIVE_PAINTED_FROZEN_PEAKS PASS real realm and gallery art, untouched route and deployment")
	quit()
