extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	var b=scene.battle;var gold:int=b.gold
	scene.move_button.pressed.emit()
	assert(scene.move_button.text=="CANCEL MOVE" and scene.field.highlighted_cells().size()==b.path.size())
	scene._tile(Vector2i(1,1))
	assert(scene.mode=="move" and b.gold==gold and b.towers.is_empty())
	scene._tile(Vector2i(1,2))
	assert(scene.mode=="build" and b.hero_cell==Vector2(1,2) and scene.field.highlighted_cells().is_empty())
	scene.launch.pressed.emit();b.queue.clear();b.spawn("scout")
	scene.skill_button.pressed.emit()
	assert(scene.skill_button.text=="CANCEL SKILL" and Vector2i(0,2) in scene.field.highlighted_cells())
	scene._tile(Vector2i(9,7));assert(scene.mode=="skill" and b.skill_cd==0)
	scene.pause_button.pressed.emit()
	assert(scene.field.highlighted_cells().is_empty())
	scene._tile(Vector2i(0,2));assert(b.skill_cd==0 and b.gold==gold)
	scene.pause_button.pressed.emit()
	assert(scene.mode=="skill")
	scene._tile(Vector2i(0,2))
	assert(scene.mode=="build" and b.skill_cd>0 and b.gold==gold)
	print("NATIVE_TARGETING_OVERLAY PASS valid field highlights, cancel/invalid taps, pause protection, real skill")
	quit()
