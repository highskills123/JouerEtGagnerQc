extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.show_menu();await process_frame
	scene.home_modes.pressed.emit();await process_frame
	assert("EMBERGLASS COURT" in scene.home_training[0].text)
	scene.home_training[0].pressed.emit();await process_frame
	assert(scene.emberglass_trial)
	scene.show_menu()
	var before:String=scene.campaign.export_backup()
	scene.show_training_hall();await process_frame
	assert(scene.training_hall_buttons.size()==16 and scene.training_filter=="all")
	scene.training_filter_buttons.perfect.pressed.emit()
	assert(scene.training_empty.visible)
	assert(scene.ink_journal.record_success(15,15))
	scene.training_filter_buttons.perfect.pressed.emit()
	assert(scene.training_hall_buttons[26].visible and not scene.training_hall_buttons[25].visible and not scene.training_empty.visible)
	scene.training_filter_buttons.uncleared.pressed.emit()
	assert(not scene.training_hall_buttons[26].visible and scene.training_hall_buttons[25].visible)
	scene.training_filter_buttons.all.pressed.emit()
	for b in scene.training_hall_buttons.values():assert(b.visible)
	assert(scene.campaign.export_backup()==before)
	print("NATIVE_TRAINING_FILTERS PASS featured direct entry, actual records, filter reset and campaign unchanged")
	quit()
