extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.start(0)
	await process_frame
	assert(scene.upgrade_button.disabled)
	scene._tile(Vector2i(1,1))
	assert(scene.battle.towers.size()==1)
	assert(is_equal_approx(scene.field.selected_range(),1.65))
	assert(scene.battle.upgrade_price(Vector2i(1,1))==81)
	assert("81" in scene.upgrade_button.text)
	var gold:int=scene.battle.gold
	scene._tile(Vector2i(1,1))
	assert(scene.battle.gold==gold)
	scene.upgrade_button.pressed.emit()
	assert(scene.battle.gold==gold-81)
	assert(is_equal_approx(scene.field.selected_range(),1.85))
	assert("Lv.2" in scene.tower_info.text)
	scene._tile(Vector2i(0,2))
	assert(scene.field.selected_range()==0)
	assert(scene.upgrade_button.disabled)
	print("NATIVE_RANGE PASS live radius, exact upgrade cost, no double spend, invalid route")
	quit()
