extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame
	var before:String=scene.campaign.export_backup()
	scene.show_realms();await process_frame
	assert("Story" in scene.difficulty_button.text)
	scene.difficulty_button.pressed.emit()
	assert(scene.chosen_difficulty=="hard" and "Elite" in scene.difficulty_button.text)
	scene.start(0);await process_frame
	var b=scene.battle
	assert(b.lives==12 and b.gold==roundi(float(b.map.gold)*0.96))
	b.begin_wave();b.spawn("scout")
	assert(is_equal_approx(b.enemies[0].max_hp,float(scene.catalog.enemies.scout.hp)*1.55))
	scene.show_menu();scene.show_realms();scene.difficulty_button.pressed.emit()
	assert(scene.chosen_difficulty=="nightmare")
	scene.start(0);await process_frame
	assert(scene.battle.lives==10 and scene.battle.difficulty.speed==1.26)
	scene.show_menu();scene.start(10,true)
	assert(scene.battle.lives==15 and scene.battle.difficulty.name=="Story")
	assert(scene.campaign.export_backup()==before)
	scene.show_menu();scene.show_realms();scene.difficulty_button.pressed.emit()
	assert(scene.chosen_difficulty=="siege")
	scene.difficulty_button.pressed.emit()
	assert(scene.chosen_difficulty=="normal")
	print("NATIVE_DIFFICULTY PASS real Story/Elite/Nightmare configuration, untouched campaign and fixed trials")
	quit()
