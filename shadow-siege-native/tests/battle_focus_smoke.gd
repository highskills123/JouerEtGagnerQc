extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame
	scene.start(0);await process_frame;await process_frame
	print("BATTLE_FIELD_HEIGHT ",scene.field.size.y)
	assert(scene.field.size.y>=580 and scene.title_label.get_global_rect().end.y<=scene.get_viewport_rect().end.y+1)
	assert(scene.roster_buttons.blade.button_pressed)
	scene.roster_buttons.frost.pressed.emit()
	assert(scene.battle.selected_type=="frost" and scene.roster_buttons.frost.button_pressed and not scene.roster_buttons.blade.button_pressed)
	scene.roster_buttons.frost.pressed.emit();assert(scene.roster_buttons.frost.button_pressed)
	assert(scene.speed_button.text=="1× SPEED")
	scene.speed_button.pressed.emit();assert(scene.speed==2 and scene.speed_button.text=="2× SPEED")
	scene.speed_button.pressed.emit();assert(scene.speed==3)
	scene.speed_button.pressed.emit();assert(scene.speed==1)
	for b in [scene.launch,scene.pause_button,scene.speed_button,scene.scout_button,scene.move_button,scene.skill_button]:
		assert(b.size.y>=72)
	scene._tile(Vector2i(1,1));assert(scene.battle.tower_at(Vector2i(1,1)).type=="frost")
	print("NATIVE_BATTLE_FOCUS PASS larger field, actual active guardian highlight, speed indicator and preserved large touch controls")
	quit()
