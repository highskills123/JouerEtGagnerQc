extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var before:String=scene.campaign.export_backup()
	var path:="user://ink-trial-%d.json" % Time.get_ticks_usec()
	scene.ink_journal=load("res://scripts/training.gd").new(path)
	scene.show_training_hall();await process_frame
	assert(scene.training_hall_buttons.size()==20)
	scene.training_hall_buttons[26].pressed.emit();await process_frame
	var b=scene.battle
	assert(scene.ink_trial and not scene.rune_trial and not scene.archive_trial and b.hero_id=="ren" and b.towers.size()==2)
	for cell in [Vector2i(1,4),Vector2i(3,6),Vector2i(5,5),Vector2i(7,5),Vector2i(7,4),Vector2i(5,3)]:
		assert(b.place(cell,"spirit"))
	assert(b.begin_wave())
	var veil_phases:Dictionary={}
	for i in range(10000):
		if b.hero_cd<=0:
			var target:Dictionary={}
			for e in b.enemies:
				if b.ink_veiled(e) and (target.is_empty() or e.progress>target.progress):target=e
			if not target.is_empty() and b.hero_cell.distance_to(b.point(target))>1.0:
				var nearest:Vector2=b.path[0]
				for tile in b.path:
					if tile.distance_to(b.point(target))<nearest.distance_to(b.point(target)):nearest=tile
				b.move_hero(Vector2i(nearest))
		b.step(0.05)
		for e in b.enemies:
			if e.type=="ink":veil_phases[SiegeInkFX.visual(e).pose]=true
		if b.phase!="wave":break
	print("INK_TRIAL_RESULT ",b.phase," lives=",b.lives," veils=",b.ink_veils_broken," phases=",veil_phases.keys())
	assert(veil_phases.size()==4)
	assert(b.phase=="won" and b.lives==15 and b.ink_veils_broken>=3)
	assert(scene.ink_journal.clears==1 and scene.ink_journal.perfect==1 and scene.campaign.export_backup()==before)
	scene._battle_finished(true);assert(scene.ink_journal.clears==1)
	assert(load("res://scripts/training.gd").new(path).perfect==1)
	print("NATIVE_INKBREAKER PASS reference real wave, hero counters and independent record")
	scene.combat_audio.stop_all();scene.queue_free();await process_frame
	quit()
