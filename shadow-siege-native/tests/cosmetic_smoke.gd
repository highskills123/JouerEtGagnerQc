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
	assert(scene.collection_buttons.size()==5)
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
	assert(scene.battle.hero_tint==Color("#ffd090"))
	assert(scene.battle.guardian_tint==Color("#ffd090"))
	assert(scene.battle.hero.damage==scene.catalog.heroes.akira.damage)
	assert(scene.battle.gold==scene.catalog.maps[0].gold)
	for suffix in ["",".bak",".tmp"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("NATIVE_COSMETIC PASS locked preview, earned stars, equip and reload, battle tint and unchanged stats")
	quit()
