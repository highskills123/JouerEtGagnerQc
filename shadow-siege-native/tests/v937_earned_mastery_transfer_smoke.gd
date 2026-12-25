extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;scene.set_process(false)
	var stable:String=scene.campaign.export_backup()
	var exact:=FileAccess.get_file_as_string("res://tests/fixtures/v937-earned-mastery.json")
	scene.show_backup();scene.mastery_backup_button.pressed.emit();await process_frame
	scene.mastery_backup_text.text=exact;scene.mastery_restore_button.pressed.emit()
	assert(scene.mastery_backup_notice.text=="Local mastery restored and saved." and JSON.parse_string(scene.export_mastery())==JSON.parse_string(exact))
	assert(scene.rift_journal.clears==1 and scene.rift_journal.perfect==1 and scene.crossroads_journal.clears==1)
	assert(scene.daily_record.streak(20012)==1 and scene.daily_record.perfect(20012) and scene.survival_record.best==1)
	scene.mastery_backup_text.text="{}";scene.mastery_restore_button.pressed.emit()
	assert("preserved" in scene.mastery_backup_notice.text and JSON.parse_string(scene.export_mastery())==JSON.parse_string(exact))
	scene.show_training_hall();await process_frame;scene.training_hall_buttons[31].pressed.emit();await process_frame
	var b=scene.battle
	for pair in [[Vector2i(1,3),"blade"],[Vector2i(4,3),"spirit"],[Vector2i(5,3),"flame"],[Vector2i(5,2),"frost"],[Vector2i(7,2),"spirit"]]:assert(b.place(pair[0],pair[1]))
	for w in range(2):
		assert(b.begin_wave())
		for i in range(10000):
			b.step(.05)
			if b.phase!="wave":break
		if b.phase!="build":break
	assert(b.phase=="won" and b.rift_exposed_ids.size()>=4 and scene.rift_journal.clears==2 and scene.rift_journal.perfect==2)
	assert(scene.daily_record.perfect(20012) and scene.survival_record.best==1 and scene.campaign.export_backup()==stable)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame
	var restored=load("res://main.tscn").instantiate();root.add_child(restored);await process_frame
	assert(restored.rift_journal.clears==2 and restored.rift_journal.perfect==2)
	assert(restored.daily_record.perfect(20012) and restored.crossroads_journal.clears==1 and restored.survival_record.best==1)
	assert(restored.campaign.export_backup()==stable and restored.checkpoint.export_checkpoint(restored.catalog,25).is_empty())
	print("NATIVE_V937_EARNED_MASTERY_TRANSFER PASS exact V937 UI export of genuine Rift, daily Crossroads and Survival clears; restore, real Rift replay and complete persistence")
	quit()
