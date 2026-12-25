extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;await process_frame
	var logo:TextureRect=scene.home_logo
	assert(is_instance_valid(logo) and logo.is_visible_in_tree())
	assert(logo.texture.resource_path.ends_with("shadow-siege-wordmark.webp") and logo.texture.get_size()==Vector2(1536,352))
	var img:Image=logo.texture.get_image()
	if img.is_compressed():img.decompress()
	assert(img.detect_alpha()!=Image.ALPHA_NONE and img.get_used_rect().size.x>1350)
	assert(logo.mouse_filter==Control.MOUSE_FILTER_IGNORE and logo.size.y>=100)
	assert(logo.get_global_rect().end.y<scene.portrait_art.get_global_rect().position.y)
	assert(scene.portrait_art.size.y>=480 and scene.portrait_art.texture is AtlasTexture)
	assert(scene.home_training.is_empty() and scene.home_browse==null and scene.home_guardians==null and scene.home_backup==null)
	for button in [scene.home_play,scene.home_modes,scene.home_armory,scene.home_options]:
		assert(button.is_visible_in_tree() and button.size.y>=72 and button.get_global_rect().end.y<=scene.get_viewport_rect().end.y)
	assert(scene.home_play.size.x>scene.home_modes.size.x and scene.home_play.size.y>scene.home_modes.size.y)
	scene.home_play.pressed.emit();await process_frame;assert(scene.battle!=null)
	scene.show_menu();await process_frame
	assert(scene.home_logo.is_visible_in_tree())
	print("NATIVE_HOME_WORDMARK PASS original detailed wordmark, preserved original hero art, only four home actions and actual Play")
	quit()
