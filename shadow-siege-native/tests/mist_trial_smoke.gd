extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame;await process_frame
	var before:String=scene.campaign.export_backup()
	var path:="user://mist-trial-%d.json" % Time.get_ticks_usec()
	scene.mist_journal=load("res://scripts/training.gd").new(path)
	scene.home_modes.pressed.emit();await process_frame
	if not scene.mode_extras_open:scene.mode_extras_button.pressed.emit();await process_frame;await process_frame
	assert(scene.home_training_hall.is_visible_in_tree() and scene.home_training_hall.size.y>=72 and scene.home_training[1].get_global_rect().end.y<=scene.get_viewport_rect().end.y)
	scene.home_training_hall.pressed.emit();await process_frame
	assert(scene.training_hall_buttons.size()==20)
	scene.training_hall_buttons[11].pressed.emit();await process_frame
	var b=scene.battle
	assert(scene.mist_trial and b.hero_id=="yuki" and b.towers.size()==2)
	for cell in [Vector2i(2,2),Vector2i(2,4),Vector2i(3,4),Vector2i(5,3),Vector2i(5,4),Vector2i(5,5),Vector2i(3,5)]:
		assert(b.place(cell,"spirit"))
	for cell in [Vector2i(3,2),Vector2i(5,2)]:
		assert(b.place(cell,"frost"))
	assert(b.begin_wave())
	for i in range(6000):
		for e in b.enemies:
			if e.mist_charge>0 and b.skill_cd==0:b.cast(Vector2i(b.point(e).round()))
		b.step(0.05)
		if b.phase!="wave":break
	print("MIST_TRIAL_RESULT ",b.phase," lives=",b.lives," stopped=",b.mist_veils_broken)
	assert(b.phase=="won" and b.lives==15 and b.mist_veils_broken==2)
	assert(scene.mist_journal.clears==1 and scene.mist_journal.perfect==1 and scene.campaign.export_backup()==before)
	scene._battle_finished(true);assert(scene.mist_journal.clears==1)
	assert(load("res://scripts/training.gd").new(path).perfect==1)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("NATIVE_MIST_TRIAL PASS actual fight through Training Hall, both veils dispersed, 15/15, independent record")
	quit()
