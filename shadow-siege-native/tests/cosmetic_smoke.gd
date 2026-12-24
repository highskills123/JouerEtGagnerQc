extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	var path:="user://cosmetic-test-%d.json" % Time.get_ticks_usec()
	scene.campaign=load("res://scripts/campaign.gd").new(scene.catalog.maps.size(),path)
	scene.show_collection()
	await process_frame
	assert(scene.collection_buttons.size()==7)
	assert(scene.collection_ornaments.size()==6 and not scene.collection_ornaments.has("default"))
	await process_frame
	for layer in scene.collection_ornaments.values():assert(layer.size.x>=100 and layer.size.y>=100)
	var img:Image=scene.SKIN_ORNAMENT.get_image()
	var variants:Dictionary={}
	for i in range(6):
		var layer:=img.get_region(Rect2i(0,i*256,256,256))
		assert(layer.get_used_rect().has_area())
		var signature:=hash(layer.get_data())
		assert(not variants.has(signature));variants[signature]=true
	assert(scene.collection_buttons.ember.disabled)
	assert(not scene.campaign.equip_skin("hero","ember"))
	assert(scene.campaign.record_win(0,15,15))
	scene.show_collection()
	await process_frame
	assert(not scene.collection_buttons.ember.disabled)
	scene.collection_buttons.ember.pressed.emit()
	await process_frame
	assert(scene.campaign.hero_skin=="ember")
	assert(scene.collection_buttons.ember.disabled)
	assert(scene.campaign.guardian_skin=="default")
	assert(scene.campaign.equip_skin("guardian","ember"))
	assert(not scene.campaign.equip_skin("guardian","moon"))
	var restored=load("res://scripts/campaign.gd").new(scene.catalog.maps.size(),path)
	assert(restored.hero_skin=="ember" and restored.guardian_skin=="ember")
	assert(restored.total_stars()==3)
	scene.campaign=restored
	scene.show_menu();scene.start(0)
	assert(scene.battle.hero_skin_id=="ember" and scene.battle.guardian_skin_id=="ember")
	assert(scene.battle.hero_tint==Color("#ffd090"))
	assert(scene.battle.guardian_tint==Color("#ffd090"))
	assert(scene.battle.hero.damage==scene.catalog.heroes.akira.damage)
	assert(scene.battle.gold==scene.catalog.maps[0].gold)
	for suffix in ["",".bak",".tmp"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("NATIVE_COSMETIC PASS locked preview, earned stars, equip and reload, battle tint and unchanged stats")
	quit()
