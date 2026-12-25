extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false)
	for i in range(6):assert(scene.campaign.record_win(i,15,15))
	scene.chosen_difficulty="siege";scene.start(5);await process_frame;await process_frame
	var b=scene.battle;b.wave=3;b.phase="build";var gold:int=b.gold
	scene.scout_button.pressed.emit();await process_frame;await process_frame;await process_frame
	var dialog=scene.scout_dialog
	assert(dialog is SiegePreviewDialog and dialog.visible and dialog.get_ok_button().text=="READY")
	var view:=Rect2(Vector2.ZERO,scene.get_viewport_rect().size)
	assert(view.encloses(dialog.card.get_global_rect()) and view.encloses(dialog.get_ok_button().get_global_rect()))
	assert(scene.scout_lane_cards.size()==2 and not scene.scout_cards.is_empty())
	scene.show_wave_intel();assert(scene.scout_dialog==dialog)
	dialog.get_ok_button().pressed.emit();await process_frame
	assert(not is_instance_valid(dialog) and b.gold==gold and b.wave==3 and b.phase=="build")
	print("NATIVE_SCOUT_GAME_DIALOG_BOUNDS PASS real dual-lane intelligence in game-style bounded scroll, ready dismiss and no combat mutation")
	quit()
