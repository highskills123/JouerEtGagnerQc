extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.chosen_hero="yuki"
	scene.start(0);await process_frame
	var b=scene.battle
	assert(b.begin_wave())
	b.lives=0;b.step(0.1);await process_frame;await process_frame
	assert(b.phase=="lost" and scene.result_overlay!=null)
	assert(scene.result_realm_art.texture.get_width()==480 and scene.result_hero_art.texture==scene.hero_portrait("yuki"))
	assert(scene.result_share_text.is_empty() and scene.result_copy==null and scene.result_retry.visible)
	assert(scene.result_retry.get_global_rect().end.y<=scene.get_viewport_rect().end.y)
	scene.result_retry.pressed.emit();await process_frame
	assert(scene.battle.phase=="build" and scene.result_overlay==null)
	print("NATIVE_RESULT_ART PASS correct actual realm and hero illustrations on defeat, no misleading share score, retry preserved")
	quit()
