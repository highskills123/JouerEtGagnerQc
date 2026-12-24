extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var before:String=scene.campaign.export_backup()
	var path:="user://rune-trial-%d.json" % Time.get_ticks_usec()
	scene.rune_journal=load("res://scripts/training.gd").new(path)
	scene.home_modes.pressed.emit();await process_frame;scene.home_training_hall.pressed.emit();await process_frame
	assert(scene.training_hall_buttons.size()==15)
	scene.training_hall_buttons[14].pressed.emit();await process_frame
	var b=scene.battle
	assert(scene.rune_trial and b.hero_id=="yuki" and b.towers.size()==2)
	assert(b.place(Vector2i(1,0),"exorcist"))
	for cell in [Vector2i(0,0),Vector2i(3,1),Vector2i(3,2),Vector2i(1,3),Vector2i(3,3),Vector2i(3,4),Vector2i(3,6)]:assert(b.place(cell,"spirit"))
	assert(b.begin_wave())
	var cast_once:=false
	for i in range(12000):
		if not cast_once and not b.enemies.is_empty():
			cast_once=b.cast(Vector2i(b.point(b.enemies[0]).round()))
		b.step(0.05)
		if b.phase!="wave":break
	print("RUNE_TRIAL_RESULT ",b.phase," lives=",b.lives," leeches=",b.leeches_defeated," recovery=",b.weaver_recovery_time)
	assert(b.phase=="won" and b.lives==15 and b.leeches_defeated==6 and b.weaver_recovery_time>=5.0)
	assert(scene.rune_journal.clears==1 and scene.rune_journal.perfect==1 and scene.campaign.export_backup()==before)
	scene._battle_finished(true);assert(scene.rune_journal.clears==1)
	assert(load("res://scripts/training.gd").new(path).perfect==1)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("NATIVE_RUNE_TRIAL PASS real six Leeches and supported skill recovery, independent mastery")
	quit()
