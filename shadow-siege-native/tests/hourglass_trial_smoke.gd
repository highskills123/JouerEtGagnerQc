extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var before:String=scene.campaign.export_backup()
	var path:="user://hourglass-trial-%d.json" % Time.get_ticks_usec()
	scene.hourglass_journal=load("res://scripts/training.gd").new(path)
	scene.show_training_hall();await process_frame
	assert(scene.training_hall_buttons.size()==13)
	scene.training_hall_buttons[27].pressed.emit();await process_frame
	var b=scene.battle
	assert(scene.hourglass_trial and not scene.clockwork_trial and b.hero_id=="yuki" and b.towers.size()==2)
	for cell in [Vector2i(1,3),Vector2i(3,3),Vector2i(4,3),Vector2i(6,4),Vector2i(7,5)]:
		assert(b.place(cell,"frost"))
	for cell in [Vector2i(6,5),Vector2i(7,4)]:
		assert(b.place(cell,"spirit"))
	assert(b.begin_wave())
	for i in range(10000):
		b.step(0.05)
		if b.phase!="wave":break
	print("HOURGLASS_TRIAL_RESULT ",b.phase," lives=",b.lives," stopped=",b.hourglass_stopped)
	assert(b.phase=="won" and b.lives==15 and b.hourglass_stopped>=4)
	assert(scene.hourglass_journal.clears==1 and scene.hourglass_journal.perfect==1 and scene.campaign.export_backup()==before)
	scene._battle_finished(true);assert(scene.hourglass_journal.clears==1)
	assert(load("res://scripts/training.gd").new(path).perfect==1)
	print("NATIVE_HOURGLASS_TRIAL PASS actual distinct stops, perfect shrine and independent record")
	quit()
