extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame;await process_frame
	var before:String=scene.campaign.export_backup()
	var path:="user://moonwatch-trial-%d.json" % Time.get_ticks_usec()
	scene.moonwatch_journal=load("res://scripts/training.gd").new(path)
	scene.home_modes.pressed.emit();await process_frame;scene.home_training_hall.pressed.emit();await process_frame
	assert(scene.training_hall_buttons.size()==18)
	scene.training_hall_buttons[19].pressed.emit();await process_frame
	var b=scene.battle
	assert(scene.moonwatch_trial and b.hero_id=="ren" and b.towers.size()==2)
	for cell in [Vector2i(0,2),Vector2i(2,4),Vector2i(3,4),Vector2i(4,1),Vector2i(5,4),Vector2i(5,5)]:
		assert(b.place(cell,"spirit"))
	assert(b.place(Vector2i(2,1),"beacon"))
	assert(b.place(Vector2i(3,2),"beacon"))
	assert(b.begin_wave())
	for i in range(6000):
		b.step(0.05)
		if b.phase!="wave":break
	print("MOONWATCH_RESULT ",b.phase," lives=",b.lives," reveals=",b.stalkers_revealed)
	assert(b.phase=="won" and b.lives==15 and b.stalkers_revealed>=3)
	assert(scene.moonwatch_journal.clears==1 and scene.moonwatch_journal.perfect==1 and scene.campaign.export_backup()==before)
	scene._battle_finished(true);assert(scene.moonwatch_journal.clears==1)
	assert(load("res://scripts/training.gd").new(path).perfect==1)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("NATIVE_MOONWATCH PASS real wave with three+ passive reveals, 15/15, independent mastery")
	quit()
