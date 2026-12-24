extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var art:Texture2D=scene.hero_portrait("akira","ember")
	var img:Image=art.get_image()
	if img.is_compressed():img.decompress()
	assert(art.get_width()==768 and art.get_height()==768 and img.detect_alpha()!=Image.ALPHA_NONE)
	for variant in ["default","moon","solar"]:assert(art!=scene.hero_portrait("akira",variant))
	scene.show_collection();await process_frame
	assert(scene.collection_previews.ember.texture==art and scene.collection_previews.ember.self_modulate==Color.WHITE)
	scene.show_skin_detail("ember");await process_frame
	assert(scene.skin_detail_art.texture==art and scene.skin_detail_art.get_child_count()==0 and scene.skin_detail_art.self_modulate==Color.WHITE)
	for i in range(2):assert(scene.campaign.record_win(i,15,15))
	scene.show_skin_detail("ember");await process_frame
	assert(not scene.skin_detail_equip.disabled);scene.skin_detail_equip.pressed.emit()
	scene.start(0);await process_frame
	assert(scene.battle.hero_skin_id=="ember" and scene.field.hero_texture()==art and scene.battle.hero==scene.catalog.heroes.akira)
	assert(scene.battle.begin_wave())
	print("NATIVE_EMBER_AKIRA PASS real 768px distinct costume, free earned equip and unmodified combat stats")
	quit()
