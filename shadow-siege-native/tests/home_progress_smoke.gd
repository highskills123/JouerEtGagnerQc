extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var base:="user://home-progress-%d.json" % Time.get_ticks_usec()
	scene.campaign=load("res://scripts/campaign.gd").new(25,base)
	scene.show_menu();await process_frame;scene.home_armory.pressed.emit();await process_frame
	assert("Ember Gold" in scene.home_goal.text and "3 stars to go" in scene.home_goal.text)
	assert("+6" in scene.home_guardian_goal.text and "3 stars to go" in scene.home_guardian_goal.text)
	scene.show_menu();scene.home_modes.pressed.emit();await process_frame
	assert("18 TRIALS" in scene.home_training_hall.text)
	scene.show_menu();scene.home_armory.pressed.emit();await process_frame
	assert(scene.home_goal.get_global_rect().end.y<=scene.get_viewport_rect().end.y)
	assert(scene.campaign.record_win(0,15,15))
	scene.show_menu();await process_frame;scene.home_armory.pressed.emit();await process_frame
	assert("Moonlight" in scene.home_goal.text and "3 stars to go" in scene.home_goal.text)
	assert(scene.campaign.record_win(1,11,15))
	scene.show_menu();await process_frame;scene.home_armory.pressed.emit();await process_frame
	assert("Moonlight" in scene.home_goal.text and "1 star to go" in scene.home_goal.text)
	for i in range(2,13):assert(scene.campaign.record_win(i,15,15))
	var old_path:="user://home-training-progress-%d.json" % Time.get_ticks_usec()
	scene.clockwork_journal=load("res://scripts/training.gd").new(old_path)
	assert(scene.clockwork_journal.record_success(15,15))
	scene.show_menu();await process_frame;scene.home_armory.pressed.emit();await process_frame
	assert(scene.home_goal.text=="ALL CAMPAIGN SKINS UNLOCKED")
	assert(scene.home_guardian_goal.text=="ALL 33 GUARDIANS UNLOCKED")
	var mastered:=0
	for trial in scene.training_catalog():
		if trial[3].clears>0:mastered+=1
	scene.show_menu();scene.home_modes.pressed.emit();await process_frame
	assert("%d CLEARED" % mastered in scene.home_training_hall.text)
	scene.show_menu();scene.home_armory.pressed.emit();await process_frame
	assert(scene.home_goal.get_global_rect().end.y<=scene.get_viewport_rect().end.y)
	for path in [base,base+".bak",base+".tmp",old_path]:
		if FileAccess.file_exists(path):DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("NATIVE_HOME_PROGRESS PASS live star goals, accurate trial tally, completed state and touch safe")
	quit()
