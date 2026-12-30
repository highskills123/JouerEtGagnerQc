extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var before:String=scene.campaign.export_backup()
	scene.show_enemy_guide();await process_frame
	for kind in ["riftduelist","sphinx","nullscribe","ink","leech"]:
		scene.enemy_guide_cards[kind].inspect.pressed.emit();await process_frame
		assert(scene.enemy_preview_frames.is_empty() and scene.enemy_preview_timer.is_stopped())
		if kind=="nullscribe":assert(scene.enemy_preview_motion.text=="PLAY CLEANSE")
		if kind=="ink":assert(scene.enemy_preview_motion.text=="PLAY VEIL BREAK")
		if kind=="leech":assert(scene.enemy_preview_motion.text=="PLAY DRAIN")
		scene.enemy_preview_motion.pressed.emit();assert(scene.enemy_preview_frames.size()==4 and not scene.enemy_preview_timer.is_stopped())
		var hashes:Dictionary={}
		for i in range(4):
			var art:Texture2D=scene.enemy_preview_art.texture
			assert(art.resource_path.ends_with("%s-%d.webp" % [scene.FIELD.ENEMY_POSE_PREFIX[scene.enemy_preview_family(kind)],i]))
			var im:Image=art.get_image();if im.is_compressed():im.decompress()
			hashes[hash(im.get_data())]=true
			scene.advance_enemy_preview_frame()
		assert(hashes.size()==4)
		if kind=="riftduelist":scene.enemy_preview_motion.pressed.emit()
		assert(scene.enemy_preview_timer.is_stopped() and scene.enemy_preview_art.texture==scene.enemy_portrait(kind) and scene.enemy_preview_frames.is_empty())
		var timer:Timer=scene.enemy_preview_timer
		scene.enemy_preview_dialog.confirmed.emit();await process_frame
		assert(not is_instance_valid(timer) and scene.enemy_preview_frames.is_empty())
	assert(scene.campaign.export_backup()==before and scene.battle==null)
	print("NATIVE_ENEMY_MOTION_PREVIEW PASS opt-in exact four unique Rift gait and Sphinx charge poses, proper idle return, no retained timer or campaign state")
	quit()
