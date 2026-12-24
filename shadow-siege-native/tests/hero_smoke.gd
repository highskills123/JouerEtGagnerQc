extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.show_heroes()
	await process_frame
	assert(scene.hero_buttons.size()==7)
	for id in scene.catalog.heroes:
		assert(scene.hero_buttons[id].icon!=null)
		scene.hero_buttons[id].pressed.emit()
		assert(scene.chosen_hero==id and scene.hero_buttons[id].button_pressed)
	scene.hero_buttons["ren"].pressed.emit()
	scene.show_menu()
	await process_frame
	scene.start(0)
	await process_frame
	assert(scene.battle.hero_id=="ren")
	assert(scene.battle.hero.damage==39 and scene.battle.hero.range==2.9)
	assert(scene.battle.hero.skillDamage==155)
	scene.select_hero("yuki")
	assert(scene.battle.hero_id=="ren" and scene.chosen_hero=="ren")
	print("NATIVE_HERO PASS seven real portrait cards and selected live battle stats")
	quit()
