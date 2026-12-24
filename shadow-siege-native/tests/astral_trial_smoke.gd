extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame;await process_frame
	var before:String=scene.campaign.export_backup()
	var path:="user://astral-trial-%d.json" % Time.get_ticks_usec()
	scene.astral_journal=load("res://scripts/training.gd").new(path)
	scene.home_modes.pressed.emit();await process_frame;scene.home_training_hall.pressed.emit();await process_frame
	assert(scene.training_hall_buttons.size()==15)
	scene.training_hall_buttons[12].pressed.emit();await process_frame
	var b=scene.battle
	assert(scene.astral_trial and b.hero_id=="yuki" and b.towers.size()==2)
	for cell in [Vector2i(0,3),Vector2i(1,5),Vector2i(2,2),Vector2i(3,4),Vector2i(3,5),Vector2i(5,5)]:
		assert(b.place(cell,"spirit"))
	assert(b.place(Vector2i(0,5),"flame"))
	assert(b.place(Vector2i(5,4),"frost"))
	assert(b.begin_wave())
	for i in range(10000):
		for e in b.enemies:
			if e.type=="matriarch" and e.astral_charge>0 and b.hero_cd<=0:
				var nearest:Vector2=b.path[0]
				for tile in b.path:
					if tile.distance_to(b.point(e))<nearest.distance_to(b.point(e)):nearest=tile
				assert(b.move_hero(Vector2i(nearest)))
		b.step(0.05)
		if b.phase!="wave":break
	print("ASTRAL_TRIAL_RESULT ",b.phase," lives=",b.lives," constellations=",b.constellations_broken)
	assert(b.phase=="won" and b.lives==15 and b.constellations_broken==2)
	assert(scene.astral_journal.clears==1 and scene.astral_journal.perfect==1 and scene.campaign.export_backup()==before)
	scene._battle_finished(true);assert(scene.astral_journal.clears==1)
	assert(load("res://scripts/training.gd").new(path).perfect==1)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("NATIVE_ASTRAL_TRIAL PASS real wave, both constellations broken, independent record")
	quit()
