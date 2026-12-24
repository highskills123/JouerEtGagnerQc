extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame
	scene.start(0);await process_frame
	var b=scene.battle
	assert(scene.roster_buttons.size()==33 and scene.roster_filter=="all")
	var before:int=b.gold
	scene.roster_filter_button.pressed.emit()
	assert(scene.roster_filter=="affordable")
	for kind in scene.roster_buttons:
		assert(scene.roster_buttons[kind].visible==(int(scene.catalog.towers[kind].cost)<=before and b.guardian_available(kind)))
	assert(b.gold==before and b.towers.is_empty())
	b.gold=75;scene.update_hud()
	assert(scene.roster_buttons.blade.visible and not scene.roster_buttons.frost.visible)
	scene.roster_filter_button.pressed.emit()
	assert(scene.roster_filter=="control")
	assert(scene.roster_buttons.frost.visible and not scene.roster_buttons.blade.visible)
	b.gold=200;scene.update_hud()
	scene.roster_buttons.frost.pressed.emit();scene._tile(Vector2i(1,1))
	assert(b.tower_at(Vector2i(1,1)).type=="frost" and b.gold==95)
	scene.roster_filter_button.pressed.emit()
	assert(scene.roster_filter=="all")
	print("NATIVE_ROSTER PASS 33 all, live affordability, control filter, actual deployment and no filter spending")
	quit()
