extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.home_modes.pressed.emit();await process_frame
	assert(scene.adventure_difficulty_buttons.size()==4)
	if not scene.mode_extras_open:scene.mode_extras_button.pressed.emit();await process_frame;await process_frame
	scene.adventure_difficulty_buttons.nightmare.pressed.emit();await process_frame
	assert(scene.chosen_difficulty=="nightmare" and "215% enemy HP" in scene.adventure_difficulty_detail.text and "10 shrine" in scene.adventure_difficulty_detail.text)
	scene.show_menu();await process_frame
	assert("Nightmare" in scene.home_play.text)
	scene.home_play.pressed.emit();await process_frame
	assert(scene.battle.difficulty.name=="Nightmare" and scene.battle.max_lives==10)
	assert(scene.battle.next_wave_intel()[0].hp>35)
	scene.show_menu();scene.home_modes.pressed.emit();await process_frame
	assert(scene.adventure_difficulty_buttons.nightmare.button_pressed)
	if not scene.mode_extras_open:scene.mode_extras_button.pressed.emit();await process_frame;await process_frame
	scene.adventure_difficulty_buttons.normal.pressed.emit();await process_frame
	assert(scene.chosen_difficulty=="normal" and "100% enemy HP" in scene.adventure_difficulty_detail.text)
	print("NATIVE_ADVENTURE_DIFFICULTY PASS direct choice, actual Nightmare stats, menu selection preserved")
	quit()
