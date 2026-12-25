extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	assert(scene.campaign.record_win(0,15,15) and scene.campaign.record_win(1,15,15))
	for pair in [["spirit","moon"],["blade","ember"]]:
		assert(scene.campaign.equip_skin("guardian",pair[1]))
		var stable:String=scene.campaign.export_backup()
		scene.show_guardian_guide();await process_frame
		scene.guardian_inspect_buttons[pair[0]].pressed.emit();await process_frame
		assert(scene.guardian_preview_frames.is_empty() and scene.guardian_preview_timer.is_stopped())
		assert(scene.guardian_preview_art.modulate==Color.WHITE)
		scene.guardian_preview_motion.pressed.emit()
		assert(scene.guardian_preview_frames.size()==4 and not scene.guardian_preview_timer.is_stopped())
		var family:String=scene.guardian_preview_family(pair[0],pair[1])
		var hashes:Dictionary={}
		for pose in range(4):
			var art:Texture2D=scene.guardian_preview_art.texture
			if pose==0 and scene.FIELD.GUARDIAN_POSE_IDLE.has(family):assert(art==scene.FIELD.GUARDIAN_POSE_IDLE[family])
			else:assert(art.resource_path.ends_with("%s-%d.webp" % [scene.FIELD.GUARDIAN_POSE_PREFIX[family],pose]))
			var im:Image=art.get_image();if im.is_compressed():im.decompress()
			hashes[hash(im.get_data())]=true
			scene.advance_guardian_preview_frame()
		assert(hashes.size()==4 and scene.guardian_preview_timer.is_stopped() and scene.guardian_preview_frames.is_empty())
		assert(scene.guardian_preview_art.texture==scene.guardian_portrait(pair[0],pair[1]))
		var timer:Timer=scene.guardian_preview_timer
		scene.guardian_preview_dialog.confirmed.emit();await process_frame
		assert(not is_instance_valid(timer) and scene.campaign.export_backup()==stable)
	scene.guardian_inspect_buttons.hunter.pressed.emit();await process_frame
	assert(not is_instance_valid(scene.guardian_preview_motion) and scene.guardian_preview_frames.is_empty())
	assert(scene.battle==null)
	print("NATIVE_GUARDIAN_MOTION_PREVIEW PASS four real Moon Archer and Ember Blade poses, correct original cosmetic, idle return, no invented animation for atlas-only guardian")
	quit()
