extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var campaign:String=scene.campaign.export_backup()
	scene.show_backup();await process_frame;await process_frame
	assert(scene.backup_text.text==campaign and scene.mastery_backup_button.get_global_rect().end.y<=scene.get_viewport_rect().end.y)
	scene.mastery_backup_button.pressed.emit();await process_frame;await process_frame
	assert(scene.mastery_copy_button.disabled and "No local mastery" in scene.mastery_backup_notice.text)
	assert(scene.mastery_restore_button.get_global_rect().end.y<=scene.get_viewport_rect().end.y)
	var Training=load("res://scripts/training.gd");var Daily=load("res://scripts/daily_record.gd");var Survival=load("res://scripts/survival_record.gd")
	scene.rift_journal=Training.new("user://ui-src-rift.json");scene.daily_record=Daily.new("user://ui-src-daily.json");scene.survival_record=Survival.new("user://ui-src-survival.json")
	assert(scene.rift_journal.record_success(15,15) and scene.daily_record.record_success(20000,28,10,10) and scene.survival_record.record_wave(35))
	scene.show_mastery_backup();await process_frame
	assert(not scene.mastery_copy_button.disabled and "ready to copy" in scene.mastery_backup_notice.text)
	var copied:String=scene.mastery_backup_text.text
	assert(copied==scene.export_mastery())
	scene.mastery_backup_text.text="{}";scene.mastery_restore_button.pressed.emit()
	assert("preserved" in scene.mastery_backup_notice.text)
	scene.rift_journal=Training.new("user://rift-training-v1.json");scene.daily_record=Daily.new();scene.survival_record=Survival.new()
	scene.mastery_backup_text.text=copied;scene.mastery_restore_button.pressed.emit();await process_frame
	assert(scene.mastery_backup_notice.text=="Local mastery restored and saved." and not scene.mastery_copy_button.disabled)
	assert(scene.rift_journal.clears==1 and scene.daily_record.perfect(20000) and scene.survival_record.best==35)
	var safe:String=scene.export_mastery()
	scene.mastery_restore_button.pressed.emit()
	assert("preserved" in scene.mastery_backup_notice.text and scene.export_mastery()==safe)
	assert(scene.campaign.export_backup()==campaign and scene.checkpoint.export_checkpoint(scene.catalog,25).is_empty())
	print("NATIVE_MASTERY_BACKUP_UI PASS separate touch-visible backup, actual earned journal export, fresh restore, duplicate refusal and untouched campaign/preparation")
	quit()
