extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var art:Texture2D=scene.hero_portrait("ren")
	var img:Image=art.get_image()
	if img.is_compressed():img.decompress()
	assert(art.get_width()==384 and art.get_height()==384 and img.detect_alpha()!=Image.ALPHA_NONE)
	assert(art!=scene.hero_portrait("akira") and art!=scene.hero_portrait("yuki"))
	scene.show_heroes();await process_frame
	assert(scene.hero_buttons.ren.icon==art)
	scene.hero_buttons.ren.pressed.emit();scene.show_collection();await process_frame
	assert(scene.collection_previews.ember.texture==art)
	scene.show_training_hall();scene.training_hall_buttons[26].pressed.emit();await process_frame
	assert(scene.ink_trial and scene.battle.hero_id=="ren" and scene.field.hero_texture()==art)
	assert(scene.battle.hero==scene.catalog.heroes.ren)
	print("NATIVE_PAINTED_REN PASS detailed original hero in selection, cosmetic preview and live fixed battle")
	quit()
