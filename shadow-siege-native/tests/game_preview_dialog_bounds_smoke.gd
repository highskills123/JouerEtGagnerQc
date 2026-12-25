extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.show_enemy_guide();await process_frame
	for id in ["riftduelist","sphinx"]:
		scene.enemy_guide_cards[id].inspect.pressed.emit();await process_frame;await process_frame;await process_frame
		var dialog=scene.enemy_preview_dialog
		assert(dialog is SiegePreviewDialog and dialog.card.visible and dialog.get_ok_button().visible)
		assert(Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(dialog.card.get_global_rect()))
		assert(Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(dialog.get_ok_button().get_global_rect()))
		dialog.get_ok_button().pressed.emit();await process_frame
		assert(not is_instance_valid(dialog))
	scene.show_guardian_guide();await process_frame
	scene.guardian_inspect_buttons.blade.pressed.emit();await process_frame;await process_frame;await process_frame
	var guardian=scene.guardian_preview_dialog
	assert(guardian is SiegePreviewDialog and Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(guardian.card.get_global_rect()))
	assert(Rect2(Vector2.ZERO,scene.get_viewport_rect().size).encloses(guardian.get_ok_button().get_global_rect()))
	guardian.close_button.pressed.emit();await process_frame
	assert(not is_instance_valid(guardian) and scene.battle==null)
	print("NATIVE_GAME_PREVIEW_BOUNDS PASS game-style centered enemy and guardian dialogs, actual close/back inside logical viewport and real dismissal")
	quit()
