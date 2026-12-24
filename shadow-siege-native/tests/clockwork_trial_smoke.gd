extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var before:String=scene.campaign.export_backup()
	var path:="user://clockwork-trial-%d.json" % Time.get_ticks_usec()
	scene.clockwork_journal=load("res://scripts/training.gd").new(path)
	scene.home_modes.pressed.emit();await process_frame;scene.home_training_hall.pressed.emit();await process_frame
	assert(scene.training_hall_buttons.size()==15)
	scene.training_hall_buttons[13].pressed.emit();await process_frame
	var b=scene.battle
	assert(scene.clockwork_trial and b.hero_id=="sora" and b.towers.size()==3)
	for cell in [Vector2i(0,4),Vector2i(0,6),Vector2i(2,6),Vector2i(1,3),Vector2i(3,2),Vector2i(4,3),Vector2i(4,5)]:
		assert(b.place(cell,"spirit"))
	assert(b.place(Vector2i(3,0),"frost"))
	assert(b.place(Vector2i(4,0),"blade"))
	for t in b.towers:assert(b.set_priority(t.cell,"boss"))
	assert(b.begin_wave())
	for i in range(10000):
		b.step(0.05)
		if b.phase!="wave":break
	print("CLOCKWORK_TRIAL_RESULT ",b.phase," lives=",b.lives," locks=",b.chronolocks_broken)
	assert(b.phase=="won" and b.lives==15 and b.chronolocks_broken==2)
	assert(scene.clockwork_journal.clears==1 and scene.clockwork_journal.perfect==1 and scene.campaign.export_backup()==before)
	scene._battle_finished(true);assert(scene.clockwork_journal.clears==1)
	assert(load("res://scripts/training.gd").new(path).perfect==1)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("NATIVE_CLOCKWORK_TRIAL PASS actual fight, two time locks broken, independent record")
	quit()
