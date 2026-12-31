extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.show_menu();await process_frame
	scene.home_modes.pressed.emit();await process_frame
	assert("EMBERGLASS COURT" in scene.home_training[0].text)
	if not scene.mode_extras_open:scene.mode_extras_button.pressed.emit();await process_frame;await process_frame
	scene.home_training[0].pressed.emit();await process_frame
	assert(scene.emberglass_trial)
	scene.show_menu()
	var before:String=scene.campaign.export_backup()
	scene.show_training_hall();await process_frame
	assert(scene.training_hall_buttons.size()==20 and scene.training_filter=="all")
	scene.training_filter_buttons.perfect.pressed.emit()
	assert(scene.training_empty.visible)
	assert(scene.ink_journal.record_success(15,15))
	scene.training_filter_buttons.perfect.pressed.emit()
	assert(scene.training_hall_buttons[26].visible and not scene.training_hall_buttons[25].visible and not scene.training_empty.visible)
	scene.training_filter_buttons.uncleared.pressed.emit()
	assert(not scene.training_hall_buttons[26].visible and scene.training_hall_buttons[25].visible)
	scene.training_filter_buttons.all.pressed.emit()
	for b in scene.training_hall_buttons.values():assert(b.visible)
	assert(not scene.training_search.visible)
	scene.training_find_button.pressed.emit();await process_frame
	assert(scene.training_search.visible and scene.training_find_button.text=="CLEAR")
	assert(scene.get_viewport_rect().encloses(scene.training_find_button.get_global_rect()) and scene.get_viewport_rect().encloses(scene.training_search.get_global_rect()))
	assert(scene.training_search.get_global_rect().end.y<=scene.training_scroll.get_global_rect().position.y)
	scene.training_search.text="forbidden chronarch";scene.training_search.text_changed.emit(scene.training_search.text)
	assert(scene.training_hall_buttons[35].visible and not scene.training_hall_buttons[25].visible and not scene.training_empty.visible)
	assert(scene.training_hall_buttons.values().filter(func(card):return card.visible).size()==1)
	scene.training_filter_buttons.perfect.pressed.emit()
	assert(scene.training_empty.visible and scene.training_empty.text=="No trials match your search.")
	scene.training_search.text="Ren ink";scene.training_search.text_changed.emit(scene.training_search.text)
	assert(scene.training_hall_buttons[26].visible and not scene.training_hall_buttons[35].visible and not scene.training_empty.visible)
	scene.training_find_button.pressed.emit();await process_frame
	assert(not scene.training_search.visible and scene.training_filter=="perfect" and scene.training_search.text.is_empty())
	assert(scene.training_hall_buttons.values().filter(func(card):return card.visible).size()==1)
	scene.training_filter_buttons.all.pressed.emit()
	assert(scene.training_hall_buttons.values().filter(func(card):return card.visible).size()==20)
	assert(scene.campaign.export_backup()==before)
	print("NATIVE_TRAINING_FILTERS PASS featured direct entry, actual records, filter reset and campaign unchanged")
	quit()
