extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var base:="user://checkpoint-ui-%d.json" % Time.get_ticks_usec()
	var cp_script=load("res://scripts/battle_checkpoint.gd")
	scene.checkpoint=cp_script.new(base)
	scene.start(0);await process_frame
	scene._tile(Vector2i(1,1))
	assert(scene.battle_checkpoint_saved and scene.checkpoint.exists())
	assert(scene.battle.begin_wave())
	for i in range(10000):
		scene.battle.step(0.05)
		if scene.battle.phase!="wave":break
	assert(scene.battle.phase=="build" and scene.battle.wave==1)
	var gold:int=scene.battle.gold
	assert(scene.battle.begin_wave())
	scene.battle.step(0.1)
	# Fresh scene, same isolated checkpoint, no reconstruction of active wave.
	root.remove_child(scene);scene.queue_free()
	scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.checkpoint=cp_script.new(base);scene.show_menu();await process_frame
	assert("RESUME" in scene.home_play.text and "W2" in scene.home_play.text and "1 guardian" in scene.home_play.text and str(gold)+" G" in scene.home_play.text)
	scene.home_play.pressed.emit();await process_frame
	assert(scene.battle.phase=="build" and scene.battle.wave==1 and scene.battle.gold==gold and scene.battle.towers.size()==1)
	var stable:=FileAccess.get_file_as_string(base)
	scene.show_menu();scene.home_modes.pressed.emit();await process_frame;scene.home_training_hall.pressed.emit();scene.training_hall_buttons[23].pressed.emit();await process_frame
	assert(scene.opal_trial and FileAccess.get_file_as_string(base)==stable)
	scene.show_menu();scene.show_realms();scene.realm_buttons[0].pressed.emit();await process_frame
	assert(is_instance_valid(scene.replace_dialog) and FileAccess.get_file_as_string(base)==stable)
	scene.replace_dialog.canceled.emit();await process_frame
	assert(FileAccess.get_file_as_string(base)==stable)
	scene.realm_buttons[0].pressed.emit();await process_frame
	scene.replace_dialog.confirmed.emit();await process_frame
	assert(scene.battle.wave==0 and scene.battle.towers.is_empty())
	assert(scene.checkpoint.discard())
	print("NATIVE_CHECKPOINT_UI PASS active wave restart from prep, menu resume, no trial overwrite, cancel/confirm replacement")
	quit()
