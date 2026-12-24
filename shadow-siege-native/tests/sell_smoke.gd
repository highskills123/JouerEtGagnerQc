extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.start(0)
	await process_frame
	assert(scene.sell_button.disabled)
	scene._tile(Vector2i(1,1))
	scene.upgrade_button.pressed.emit()
	var b=scene.battle
	var before:int=b.gold
	assert(b.sell_value(Vector2i(1,1))==90 and "90" in scene.sell_button.text)
	scene.sell_button.pressed.emit()
	await process_frame
	assert(scene.sell_dialog.visible and scene.paused and b.gold==before)
	scene.sell_dialog.canceled.emit()
	await process_frame
	assert(not scene.paused and b.gold==before and b.towers.size()==1)
	b.begin_wave()
	scene.sell_button.pressed.emit()
	await process_frame
	scene.sell_dialog.confirmed.emit()
	await process_frame
	assert(b.gold==before+90 and b.towers.is_empty() and not scene.paused)
	assert(not b.sell(Vector2i(1,1)) and b.gold==before+90)
	assert(scene.sell_button.disabled)
	print("NATIVE_SELL PASS real refund, cancellation, wave pause, no duplicate refund")
	quit()
