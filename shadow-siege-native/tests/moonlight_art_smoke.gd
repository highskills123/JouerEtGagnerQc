extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame
	var base:="user://moon-art-%d.json" % Time.get_ticks_usec()
	scene.campaign=load("res://scripts/campaign.gd").new(25,base)
	var original:Texture2D=scene.hero_portrait("akira")
	var moon:Texture2D=scene.hero_portrait("akira","moon")
	assert(original!=moon and moon.get_width()==384 and moon.get_height()==384)
	var am:Image=moon.get_image();var ad:Image=original.get_image()
	if am.is_compressed():am.decompress()
	if ad.is_compressed():ad.decompress()
	assert(am.detect_alpha()!=Image.ALPHA_NONE and hash(am.get_data())!=hash(ad.get_data()))
	scene.show_collection();await process_frame
	assert(scene.collection_buttons.moon.disabled and scene.collection_previews.moon.texture==moon)
	assert(scene.campaign.record_win(0,15,15) and scene.campaign.record_win(1,15,15))
	scene.show_collection();await process_frame
	assert(not scene.collection_buttons.moon.disabled)
	scene.collection_buttons.moon.pressed.emit();await process_frame
	assert(scene.campaign.hero_skin=="moon" and scene.campaign.total_stars()==6)
	assert(scene.campaign.skin_available("moon"))
	scene.show_menu();await process_frame
	scene.start(0);await process_frame
	assert(scene.battle.hero_skin_id=="moon" and scene.field.hero_texture()==moon)
	assert(scene.battle.hero.damage==scene.catalog.heroes.akira.damage and scene.battle.hero.cooldown==scene.catalog.heroes.akira.cooldown)
	assert(load("res://scripts/campaign.gd").new(25,base).hero_skin=="moon")
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(base+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(base+suffix))
	print("NATIVE_MOONLIGHT_ART PASS genuinely distinct alpha outfit, locked preview, earn six stars, equip/persist and actual native battle without stat change")
	quit()
