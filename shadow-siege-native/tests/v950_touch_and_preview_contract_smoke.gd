extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	# An old deferred control may be freed by a quick menu transition.
	var gone:=Button.new();gone.free()
	scene.report_touch_target("DISPOSED",gone)
	assert(scene.campaign.record_win(0,15,15) and scene.campaign.record_win(1,15,15))
	assert(scene.campaign.equip_skin("guardian","moon"))
	scene.show_guardian_guide();await process_frame
	scene.guardian_search.text="Spirit Archer";scene.guardian_search.text_submitted.emit("Spirit Archer");await process_frame
	assert(scene.guardian_guide_cards.spirit.visible)
	scene.guardian_inspect_buttons.spirit.pressed.emit();await process_frame
	assert(scene.guardian_preview_art.texture==scene.PAINTED_SPIRIT_MOON)
	scene.guardian_preview_motion.pressed.emit();assert(scene.guardian_preview_frames.size()==4)
	for i in range(4):scene.advance_guardian_preview_frame()
	assert(scene.guardian_preview_timer.is_stopped())
	scene.guardian_preview_dialog.confirmed.emit();await process_frame
	assert(scene.guardian_search.text=="Spirit Archer")
	print("NATIVE_V950_TOUCH_PREVIEW_CONTRACT PASS disposed touch control safe, real search submit, genuine equipped art and opt-in attack poses")
	quit()
