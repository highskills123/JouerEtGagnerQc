extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.show_mode_menu();await process_frame
	if not scene.mode_extras_open:scene.mode_extras_button.pressed.emit();await process_frame;await process_frame
	for b in [scene.home_browse,scene.home_survival,scene.home_training_hall,scene.home_training[0],scene.home_training[1],scene.home_crossroads]:
		assert(b.icon and b.icon.get_width()==480 and b.icon.get_height()==384)
	assert(scene.home_survival.icon.resource_path==scene.realm_preview_path(0))
	assert(scene.home_training[1].icon.resource_path==scene.trial_preview_path(9,9) and scene.home_training[1].icon.resource_path!=scene.realm_preview_path(9))
	scene.home_survival.pressed.emit();await process_frame
	assert(scene.battle and scene.survival_mode and scene.realm_index==0)
	print("NATIVE_MODE_ART PASS existing actual mode entry cards show correct original 480px realm images, unchanged launch")
	quit()
