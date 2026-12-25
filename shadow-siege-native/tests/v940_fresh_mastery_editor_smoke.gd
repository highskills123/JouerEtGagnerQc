extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.show_backup();scene.mastery_backup_button.pressed.emit();await process_frame;await process_frame
	assert(scene.mastery_backup_text.text.is_empty() and scene.mastery_copy_button.disabled)
	assert("No local mastery" in scene.mastery_backup_notice.text)
	scene.mastery_backup_text.text=FileAccess.get_file_as_string("res://tests/fixtures/v937-earned-mastery.json")
	scene.mastery_restore_button.pressed.emit()
	assert(scene.mastery_backup_notice.text=="Local mastery restored and saved." and not scene.mastery_copy_button.disabled)
	assert(scene.survival_record.best==1 and scene.rift_journal.clears==1 and scene.daily_record.streak(20012)==1)
	scene.show_backup();scene.mastery_backup_button.pressed.emit();await process_frame
	assert(not scene.mastery_backup_text.text.is_empty() and not scene.mastery_copy_button.disabled)
	assert(scene.mastery_restore_button.get_global_rect().end.y<=scene.get_viewport_rect().end.y)
	print("NATIVE_V940_FRESH_MASTERY_EDITOR PASS blank fresh editor, genuine valid restore, actual re-opened export and safe touch bounds")
	quit()
