extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var art:Texture2D=scene.hero_portrait("sora")
	var img:Image=art.get_image()
	if img.is_compressed():img.decompress()
	assert(art.get_width()==768 and art.get_height()==768 and img.detect_alpha()!=Image.ALPHA_NONE)
	assert(art!=scene.hero_portrait("ren"))
	scene.show_heroes();await process_frame
	assert(scene.hero_buttons.sora.icon==art)
	scene.hero_buttons.sora.pressed.emit();scene.show_collection();await process_frame
	assert(scene.collection_previews.ember.texture==art)
	scene.start(13,true);await process_frame
	assert(scene.clockwork_trial and scene.battle.hero_id=="sora" and scene.field.hero_texture()==art and scene.skill_button.icon==art)
	assert(scene.battle.begin_wave() and scene.battle.hero==scene.catalog.heroes.sora)
	print("NATIVE_PAINTED_SORA PASS original hero selection, preview, battle command and fixed real wave")
	quit()
