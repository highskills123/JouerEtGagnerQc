extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var before:String=scene.campaign.export_backup()
	var path:="user://opal-trial-%d.json" % Time.get_ticks_usec()
	scene.opal_journal=load("res://scripts/training.gd").new(path)
	scene.home_modes.pressed.emit();await process_frame;scene.home_training_hall.pressed.emit();await process_frame
	assert(scene.training_hall_buttons.size()==15)
	scene.training_hall_buttons[23].pressed.emit();await process_frame
	var b=scene.battle
	assert(scene.opal_trial and b.hero_id=="aiko" and b.towers.size()==2)
	assert(b.place(Vector2i(0,3),"etcher") and b.place(Vector2i(2,3),"opalspear"))
	assert(b.place(Vector2i(2,4),"etcher") and b.place(Vector2i(0,4),"opalspear"))
	for cell in [Vector2i(2,5),Vector2i(4,5),Vector2i(4,6),Vector2i(5,6),Vector2i(6,4),Vector2i(6,6)]:assert(b.place(cell,"spirit"))
	assert(b.begin_wave())
	for i in range(10000):
		b.step(0.05)
		if b.phase!="wave":break
	print("OPAL_TRIAL_RESULT ",b.phase," lives=",b.lives," wards=",b.opal_wards_removed," marked=",b.opal_marked_hits)
	assert(b.phase=="won" and b.lives==15 and b.opal_wards_removed>=4 and b.opal_marked_hits>=6)
	assert(scene.opal_journal.clears==1 and scene.opal_journal.perfect==1 and scene.campaign.export_backup()==before)
	scene._battle_finished(true);assert(scene.opal_journal.clears==1)
	assert(load("res://scripts/training.gd").new(path).perfect==1)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("NATIVE_OPAL_TRIAL PASS real ward strips, distinct marked hits, 15/15 independent record")
	quit()
