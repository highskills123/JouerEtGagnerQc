extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;scene.set_process(false)
	assert(not ProjectSettings.get_setting("application/config/quit_on_go_back"))
	scene.show_backup();scene.mastery_backup_button.pressed.emit();await process_frame
	var text:=FileAccess.get_file_as_string("res://tests/fixtures/v937-earned-mastery.json")
	scene.mastery_backup_text.text=text;scene.mastery_backup_text.grab_focus();await process_frame
	assert(scene.mastery_backup_text.has_focus())
	scene.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST);await process_frame
	assert(scene.mastery_backup_text.is_inside_tree() and scene.mastery_backup_text.text==text and not scene.mastery_backup_text.has_focus())
	scene.handle_native_back();await process_frame;assert(scene.backup_text.is_inside_tree())
	scene.show_enemy_guide();await process_frame;scene.enemy_search.text="Rift Duelist";scene.enemy_search.text_changed.emit("Rift Duelist")
	scene.enemy_guide_cards.riftduelist.inspect.pressed.emit();await process_frame
	scene.handle_native_back();await process_frame;assert(not is_instance_valid(scene.enemy_preview_dialog) and scene.enemy_search.text=="Rift Duelist")
	scene.show_menu();await process_frame;scene.start(0);await process_frame;await process_frame;scene.field.set_process(false)
	var b=scene.battle;assert(b.begin_wave() and not scene.paused)
	scene.handle_native_back();await process_frame
	assert(scene.paused and b.phase=="wave" and scene.battle==b)
	var dialog:SiegeConfirmDialog
	for child in scene.get_children():
		if child is SiegeConfirmDialog and child.visible:dialog=child
	assert(is_instance_valid(dialog))
	scene.handle_native_back();await process_frame
	assert(not is_instance_valid(dialog) and not scene.paused and scene.battle==b and b.phase=="wave")
	print("NATIVE_SYSTEM_BACK PASS no auto-exit from backup editing, real preview dismiss, true battle leave confirmation and safe cancel")
	quit()
