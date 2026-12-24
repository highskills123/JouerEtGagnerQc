extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var path:="user://solar-skin-%d.json" % Time.get_ticks_usec()
	scene.campaign=load("res://scripts/campaign.gd").new(25,path)
	scene.checkpoint=load("res://scripts/battle_checkpoint.gd").new(path+"-prep")
	var solar:Texture2D=scene.hero_portrait("akira","solar")
	var img:Image=solar.get_image()
	if img.is_compressed():img.decompress()
	assert(solar.get_width()==384 and img.detect_alpha()!=Image.ALPHA_NONE and solar!=scene.hero_portrait("akira") and solar!=scene.hero_portrait("akira","moon"))
	scene.show_collection();await process_frame
	assert(scene.collection_previews.solar.texture==solar and scene.collection_previews.solar.self_modulate==Color.WHITE and scene.collection_buttons.solar.disabled)
	for i in range(12):assert(scene.campaign.record_win(i,15,15))
	scene.show_collection();await process_frame
	assert(not scene.collection_buttons.solar.disabled)
	scene.collection_buttons.solar.pressed.emit();await process_frame
	scene.start(0);await process_frame
	assert(scene.battle.hero_skin_id=="solar" and scene.field.hero_texture()==solar and scene.battle.hero==scene.catalog.heroes.akira)
	assert(scene.checkpoint.discard())
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("NATIVE_SOLAR_COSTUME PASS genuine unique art, 36-star earn, real field unchanged stats")
	quit()
