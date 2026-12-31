extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame;await process_frame
	assert(scene.home_crossroads==null)
	var campaign_before:String=scene.campaign.export_backup()
	scene.home_modes.pressed.emit();await process_frame
	if not scene.mode_extras_open:scene.mode_extras_button.pressed.emit();await process_frame;await process_frame
	assert(scene.home_crossroads.is_visible_in_tree())
	assert(scene.home_crossroads.size.y>=88)
	assert(scene.home_crossroads.get_global_rect().end.y<=scene.get_viewport_rect().end.y)
	assert("TWO ENTRANCES" in scene.home_crossroads.text)
	if not scene.mode_extras_open:scene.mode_extras_button.pressed.emit();await process_frame;await process_frame
	scene.home_crossroads.pressed.emit();await process_frame
	assert(scene.crossroads_trial and scene.training and scene.battle.alternate_path.size()==11 and scene.battle.map.waves==3)
	assert(scene.battle.lives==10 and scene.campaign.export_backup()==campaign_before)
	scene.show_menu();await process_frame
	assert(scene.home_crossroads==null and scene.home_training.is_empty())
	print("NATIVE_CROSSROADS_SHORTCUT PASS direct accessible challenge, no title clutter or campaign changes")
	quit()
