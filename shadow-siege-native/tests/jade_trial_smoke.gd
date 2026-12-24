extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame
	var before:String=scene.campaign.export_backup()
	var path:="user://jade-trial-%d.json" % Time.get_ticks_usec()
	scene.jade_journal=load("res://scripts/training.gd").new(path)
	scene.start(8,true);await process_frame
	var b=scene.battle
	assert(scene.jade_trial and b.hero_id=="ren" and b.towers.size()==2)
	for cell in [Vector2i(2,4),Vector2i(2,5),Vector2i(3,5),Vector2i(3,4),Vector2i(3,3),Vector2i(5,3)]:
		assert(b.place(cell,"spirit"))
	assert(b.place(Vector2i(0,4),"frost"))
	assert(b.begin_wave())
	for i in range(6000):
		for e in b.enemies:
			if e.jade_charge>0 and b.skill_cd==0:b.cast(Vector2i(b.point(e).round()))
		b.step(0.05)
		if b.phase!="wave":break
	print("JADE_RESULT ",b.phase," lives=",b.lives," broken=",b.jade_rituals_broken)
	assert(b.phase=="won" and b.lives==15 and b.jade_rituals_broken==2)
	assert(scene.jade_journal.clears==1 and scene.jade_journal.perfect==1)
	assert(scene.campaign.export_backup()==before)
	scene._battle_finished(true);assert(scene.jade_journal.clears==1)
	assert(load("res://scripts/training.gd").new(path).perfect==1)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("NATIVE_JADE_TRIAL PASS actual wave, both rituals broken, 15/15, independent mastery and campaign")
	quit()
