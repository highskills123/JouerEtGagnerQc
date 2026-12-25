extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var harness:=FileAccess.get_file_as_string("res://tests/android_smoke.py")
	scene.show_enemy_guide();await process_frame
	var enemies:int=scene.enemy_guide_cards.size()
	assert(enemies==scene.catalog.enemies.size() and enemies==55 and scene.enemy_guide_cards.has("riftduelist"))
	assert(scene.enemy_count.text.begins_with("%d /" % enemies))
	assert(harness.contains('wait_for(r"SS_NATIVE_ENEMY_GUIDE_COUNT all %d(?:\\n|$)")' % enemies))
	scene.show_training_hall();await process_frame
	var trials:int=scene.training_catalog().size()
	assert(trials==19 and scene.training_catalog()[-1][0]==31)
	assert(harness.count('wait_for(r"SS_NATIVE_TRAINING_FILTER all %d(?:\\n|$)")' % trials)==2)
	assert(scene.daily_rotation_catalog().size()==18)
	print("NATIVE_ANDROID_CATALOG_CONTRACT PASS exact actual 55-enemy Codex and 19-trial catalogue agree with historical Android assertions; original 18-day rotation unchanged")
	quit()
