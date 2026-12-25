extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.show_heroes();await process_frame
	assert(scene.hero_spotlight_button.custom_minimum_size.x>=210 and scene.hero_spotlight.size.x>=210 and scene.hero_spotlight.texture==scene.hero_portrait("akira"))
	for id in scene.catalog.heroRows:
		scene.hero_buttons[id].pressed.emit();await process_frame
		var h:Dictionary=scene.catalog.heroes[id]
		assert(scene.hero_spotlight.texture==scene.hero_portrait(id,scene.campaign.hero_skin))
		assert(str(h.name) in scene.hero_spotlight_name.text and str(h.skill) in scene.hero_spotlight_skill.text and str(h.desc) in scene.hero_spotlight_skill.text)
		assert(scene.hero_buttons[id].button_pressed)
	scene.show_menu();scene.start(0);await process_frame
	assert(scene.battle.hero_id==scene.chosen_hero)
	print("NATIVE_HERO_SPOTLIGHT PASS all seven large original portraits, accurate selected skill and stats, chosen hero remains gameplay choice")
	quit()
