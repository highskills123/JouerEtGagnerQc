extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	assert(scene.campaign.record_win(0,15,15) and scene.campaign.record_win(1,15,15))
	assert(scene.campaign.equip_skin("guardian","moon"))
	var before:String=scene.campaign.export_backup()
	scene.show_guardian_guide();await process_frame
	scene.guardian_search.text="Spirit Archer";scene.guardian_search.text_changed.emit("Spirit Archer")
	scene.guardian_inspect_buttons.spirit.pressed.emit();await process_frame;await process_frame
	assert(scene.guardian_preview_dialog.visible and scene.guardian_preview_art.texture==scene.PAINTED_SPIRIT_MOON)
	assert(scene.guardian_preview_art.modulate==Color.WHITE and scene.guardian_preview_skin=="moon")
	assert(scene.guardian_preview_art.size.y>=350 and "COST" in scene.guardian_preview_stats.text)
	scene.guardian_preview_dialog.confirmed.emit();await process_frame
	assert(not is_instance_valid(scene.guardian_preview_dialog) and scene.guardian_search.text=="Spirit Archer")
	scene.guardian_search.text="";scene.guardian_search.text_changed.emit("")
	scene.guardian_inspect_buttons.hunter.pressed.emit();await process_frame
	assert("EARN 12 STARS" in scene.guardian_preview_unlock.text and "Free in training" in scene.guardian_preview_unlock.text)
	assert(scene.guardian_preview_art.modulate==scene.campaign.skin_color("moon"))
	scene.guardian_preview_dialog.canceled.emit();await process_frame
	assert(scene.campaign.export_backup()==before and scene.battle==null)
	print("NATIVE_GUARDIAN_ART_PREVIEW PASS genuine equipped Moonlight art at large scale, actual attributes, free training/unlock, preserved search and campaign")
	quit()
