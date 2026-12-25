extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame
	var yuki:Texture2D=scene.hero_portrait("yuki")
	var img:Image=yuki.get_image()
	if img.is_compressed():img.decompress()
	assert(yuki.get_width()==768 and yuki.get_height()==768 and img.detect_alpha()!=Image.ALPHA_NONE)
	assert(yuki!=scene.hero_portrait("akira") and scene.hero_portrait("hana").get_width()==768 and scene.hero_portrait("hana")!=yuki)
	scene.show_heroes();await process_frame;assert(scene.hero_buttons.yuki.icon==yuki)
	scene.hero_buttons.yuki.pressed.emit();scene.show_collection();await process_frame
	assert(scene.collection_previews.ember.texture==yuki and scene.collection_ornaments.size()==6)
	scene.show_menu();await process_frame;scene.home_modes.pressed.emit();await process_frame;scene.home_training_hall.pressed.emit();await process_frame;scene.training_hall_buttons[10].pressed.emit();await process_frame
	assert(scene.battle.hero_id=="yuki" and scene.field.hero_texture()==yuki)
	assert(scene.battle.hero.skill=="Frozen Realm" and scene.battle.hero.damage==22)
	print("NATIVE_PAINTED_YUKI PASS transparent detailed frost oracle in actual hero card, cosmetic preview and fixed Storm Trial; stats untouched")
	quit()
