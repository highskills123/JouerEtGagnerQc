extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var before:String=scene.campaign.export_backup()
	var path:="user://archive-trial-%d.json" % Time.get_ticks_usec()
	scene.archive_journal=load("res://scripts/training.gd").new(path)
	scene.home_modes.pressed.emit();await process_frame;scene.home_training_hall.pressed.emit();await process_frame
	assert(scene.training_hall_buttons.size()==19)
	scene.training_hall_buttons[25].pressed.emit();await process_frame
	var b=scene.battle
	assert(scene.archive_trial and not scene.rune_trial and scene.realm_index==14 and b.hero_id=="ren" and b.towers.size()==2)
	for cell in [Vector2i(5,1),Vector2i(5,6),Vector2i(1,3),Vector2i(3,3),Vector2i(3,4),Vector2i(5,3),Vector2i(5,4),Vector2i(5,5)]:
		assert(b.place(cell,"spirit"))
	assert(b.place(Vector2i(0,2),"frost"))
	assert(b.begin_wave())
	for i in range(12000):
		for e in b.enemies:
			if e.type=="archivist" and e.study_charge>0 and b.hero_cd<=0 and b.hero_cell.distance_to(b.point(e))>1.2:
				var nearest:Vector2=b.path[0]
				for tile in b.path:
					if tile.distance_to(b.point(e))<nearest.distance_to(b.point(e)):nearest=tile
				assert(b.move_hero(Vector2i(nearest)))
		b.step(0.05)
		if b.phase!="wave":break
	print("ARCHIVE_TRIAL_RESULT ",b.phase," lives=",b.lives," seals=",b.archive_seals_broken)
	assert(b.phase=="won" and b.lives==15 and b.archive_seals_broken==2)
	assert(scene.archive_journal.clears==1 and scene.archive_journal.perfect==1 and scene.campaign.export_backup()==before)
	scene._battle_finished(true);assert(scene.archive_journal.clears==1)
	assert(load("res://scripts/training.gd").new(path).perfect==1)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("NATIVE_ARCHIVE_TRIAL PASS real two archive seals, 15/15 independent mastery")
	quit()
