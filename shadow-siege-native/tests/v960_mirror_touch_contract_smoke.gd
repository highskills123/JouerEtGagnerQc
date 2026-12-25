extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false)
	scene.show_enemy_guide();await process_frame
	scene.show_enemy_preview("empress");await process_frame
	assert(scene.enemy_preview_art.texture==scene.FIELD.mirror_portrait("empress"))
	assert(scene.enemy_preview_motion!=null and scene.enemy_preview_motion.text.contains("CHARGE"))
	scene.toggle_enemy_preview_motion()
	assert(scene.enemy_preview_frames.size()==4)
	var unique:Dictionary={}
	for art in scene.enemy_preview_frames:unique[art.resource_path]=true
	assert(unique.size()==4)
	scene.enemy_preview_dialog.get_ok_button().pressed.emit();await process_frame
	scene.start(9,true);await process_frame;scene.field.set_process(false)
	var b=scene.battle
	assert(scene.field.mirror_court and scene.field.backdrop_path==scene.FIELD.MIRROR_COURT_PATH)
	var before:String=scene.campaign.export_backup()
	for cell in [Vector2i(1,3),Vector2i(2,2),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4),Vector2i(7,3)]:assert(b.place(cell,"spirit"))
	assert(b.begin_wave())
	var real_poses:Dictionary={}
	var ward_counts:Dictionary={}
	for i in range(10000):
		b.step(1.0/30.0)
		for e in b.enemies:
			if e.type=="empress" and e.boss_phase==1:
				real_poses[scene.field.mirror_manifest_pose(e)]=true
				ward_counts[b.mirror_guards(e).size()]=true
		if b.phase!="wave":break
	assert(b.phase=="won" and b.lives==15 and b.reflections_defeated==2 and b.reflections_escaped==0 and b.mirror_defeated==1)
	assert(real_poses.size()==4 and ward_counts.has(1) and ward_counts.has(2))
	assert(scene.campaign.export_backup()==before)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_V960_MIRROR_TOUCH_CONTRACT PASS real 1/30s legal seven-Archer kit, four actual ward poses, 15/15 perfect independent trial and actual Codex pose family")
	quit()
