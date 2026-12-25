extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
	var buttons:Array=[scene.home_modes,scene.home_armory,scene.home_options]
	var assets:Array=["adventure-emblem","armory-emblem","options-emblem"]
	for i in range(3):
		var button:Button=buttons[i]
		assert(button.icon.resource_path.ends_with(assets[i]+".svg") and button.icon.get_size()==Vector2(96,96))
		var img:Image=button.icon.get_image()
		if img.is_compressed():img.decompress()
		assert(img.detect_alpha()!=Image.ALPHA_NONE)
		assert(button.is_visible_in_tree() and button.size.y>=72)
	assert(scene.home_play.icon.resource_path.ends_with("march.svg"))
	assert(scene.home_options.tooltip_text=="Options" and scene.home_options.text.is_empty())
	assert(scene.home_play.size.x>scene.home_modes.size.x and scene.home_play.size.y>scene.home_modes.size.y)
	scene.home_options.pressed.emit();await process_frame
	assert(scene.home_backup!=null)
	scene.show_menu();await process_frame
	scene.home_armory.pressed.emit();await process_frame;assert(scene.home_collection!=null)
	scene.show_menu();await process_frame
	scene.home_modes.pressed.emit();await process_frame;assert(scene.home_browse!=null)
	print("NATIVE_HOME_ACTION_EMBLEMS PASS four actual accessible home actions and original themed icons")
	quit()
