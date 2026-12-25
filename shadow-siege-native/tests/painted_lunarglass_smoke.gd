extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	for i in range(19):assert(scene.campaign.record_win(i,15,15))
	scene.chosen_difficulty="siege"
	scene.show_realms();await process_frame
	assert(scene.realm_buttons[19].icon.resource_path.ends_with("lunarglass-observatory-painted.webp"))
	scene.realm_buttons[19].pressed.emit();await process_frame
	assert(scene.field.backdrop_path.ends_with("lunarglass-observatory-painted.webp") and scene.battle.map.name=="Lunarglass Observatory")
	var img:Image=scene.field.backdrop.get_image()
	if img.is_compressed():img.decompress()
	assert(img.get_width()==1920 and img.get_height()==1536 and img.get_pixel(25,25)!=img.get_pixel(960,760))
	assert(scene.battle.alternate_path.size()==14 and scene.battle.map.waves==36)
	assert(scene.battle.begin_wave())
	print("NATIVE_PAINTED_LUNARGLASS PASS painted campaign preview, dual-route 36-wave field and start")
	quit()
