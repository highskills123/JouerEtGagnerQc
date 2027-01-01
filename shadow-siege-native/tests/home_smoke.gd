extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame;await process_frame
	assert(scene.home_training.is_empty() and scene.home_browse==null and scene.home_guardians==null and scene.home_backup==null)
	for b in [scene.home_play,scene.home_modes,scene.home_armory,scene.home_options]:
		assert(b.is_visible_in_tree() and not b.disabled and b.size.y>=72 and b.get_global_rect().end.y<=scene.get_viewport_rect().end.y)
	assert(scene.home_modes.text=="LEGION & MODES")
	assert(scene.home_play.size.x>scene.home_modes.size.x and scene.home_play.size.y>scene.home_modes.size.y)
	assert(scene.portrait_art.size.y>=480 and scene.portrait_art.texture is AtlasTexture)
	assert(scene.portrait_art.texture.region==Rect2(580,0,860,960))
	scene.home_modes.pressed.emit();await process_frame
	assert(scene.home_training.size()==2 and scene.home_browse.is_visible_in_tree())
	if not scene.mode_extras_open:scene.mode_extras_button.pressed.emit();await process_frame;await process_frame
	scene.home_training[0].pressed.emit();await process_frame
	assert(scene.emberglass_trial and scene.battle.hero_id=="akira")
	scene.show_menu();scene.home_modes.pressed.emit();await process_frame
	if not scene.mode_extras_open:scene.mode_extras_button.pressed.emit();await process_frame;await process_frame
	scene.home_training[1].pressed.emit();await process_frame
	assert(scene.mirror_trial)
	for realm in [10,5,8]:
		scene.show_menu();scene.home_modes.pressed.emit();await process_frame
		scene.home_training_hall.pressed.emit();await process_frame
		scene.training_hall_buttons[realm].pressed.emit();await process_frame
		assert(scene.training and scene.realm_index==realm)
	scene.show_menu();scene.home_armory.pressed.emit();await process_frame
	scene.home_collection.pressed.emit();await process_frame
	assert(scene.collection_buttons.size()>0)
	scene.show_menu();scene.home_options.pressed.emit();await process_frame
	scene.home_backup.pressed.emit();await process_frame
	assert(is_instance_valid(scene.backup_text))
	scene.show_menu();scene.home_play.pressed.emit();await process_frame
	assert(scene.battle and not scene.training)
	print("NATIVE_HOME PASS clean title screen, four actions, full adventure/armory/options and direct campaign")
	quit()
