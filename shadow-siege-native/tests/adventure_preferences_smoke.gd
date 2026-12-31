extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	assert(scene.chosen_difficulty=="normal" and scene.chosen_hero=="akira")
	var campaign:String=scene.campaign.export_backup()
	scene.home_modes.pressed.emit();await process_frame
	if not scene.mode_extras_open:scene.mode_extras_button.pressed.emit();await process_frame;await process_frame
	scene.adventure_difficulty_buttons.siege.pressed.emit()
	scene.show_menu();scene.show_heroes();await process_frame
	scene.hero_buttons.yuki.pressed.emit()
	assert(scene.chosen_difficulty=="siege" and scene.chosen_hero=="yuki")
	scene.queue_free();await process_frame
	var reopened=load("res://main.tscn").instantiate();root.add_child(reopened);await process_frame
	assert(reopened.chosen_difficulty=="siege" and reopened.chosen_hero=="yuki")
	assert("Siege" in reopened.home_play.text)
	assert(reopened.campaign.export_backup()==campaign and not reopened.checkpoint.exists())
	reopened.home_play.pressed.emit();await process_frame
	assert(reopened.battle.difficulty.name=="Siege" and reopened.battle.hero_id=="yuki" and reopened.battle.alternate_path.size()>0)
	assert(reopened.checkpoint.discard())
	reopened.queue_free();await process_frame
	var f:=FileAccess.open("user://adventure-preferences-v1.json",FileAccess.WRITE)
	f.store_string('{"schema":1,"difficulty":"invalid","hero":"invalid"}');f.close()
	var fallback=load("res://main.tscn").instantiate();root.add_child(fallback);await process_frame
	assert(fallback.chosen_difficulty=="normal" and fallback.chosen_hero=="akira" and fallback.campaign.export_backup()==campaign)
	print("NATIVE_ADVENTURE_PREFS PASS real selected Siege and Yuki survive reload; invalid preference fallback leaves campaign intact")
	quit()
