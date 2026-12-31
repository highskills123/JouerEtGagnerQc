extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame
	var before:String=scene.campaign.export_backup()
	var path:="user://mirror-trial-%d.json" % Time.get_ticks_usec()
	scene.mirror_journal=load("res://scripts/training.gd").new(path)
	scene.home_modes.pressed.emit();await process_frame
	if not scene.mode_extras_open:scene.mode_extras_button.pressed.emit();await process_frame;await process_frame
	scene.home_training[1].pressed.emit();await process_frame
	var b=scene.battle
	assert(scene.mirror_trial and b.hero_id=="akira" and b.towers.size()==2)
	for cell in [Vector2i(1,3),Vector2i(2,2),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4),Vector2i(7,3)]:
		assert(b.place(cell,"spirit"))
	assert(b.place(Vector2i(4,1+4),"thunder"))
	assert(b.begin_wave())
	for i in range(6000):
		for e in b.enemies:
			if not b.mirror_guards(e).is_empty() and b.skill_cd==0:b.cast(Vector2i(b.point(e).round()))
		b.step(0.05)
		if b.phase!="wave":break
	print("MIRROR_RESULT ",b.phase," lives=",b.lives," reflections=",b.reflections_defeated," escaped=",b.reflections_escaped)
	assert(b.phase=="won" and b.lives==15 and b.reflections_defeated==2 and b.reflections_escaped==0 and b.mirror_defeated==1)
	assert(scene.mirror_journal.clears==1 and scene.mirror_journal.perfect==1)
	assert(scene.campaign.export_backup()==before)
	scene._battle_finished(true);assert(scene.mirror_journal.clears==1)
	assert(load("res://scripts/training.gd").new(path).perfect==1)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("NATIVE_MIRROR_TRIAL PASS actual wave, two reflections defeated, 15/15, independent mastery and campaign")
	quit()
