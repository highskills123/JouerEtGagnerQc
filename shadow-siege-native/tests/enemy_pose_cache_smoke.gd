extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	var f=scene.field
	assert(f.enemy_pose_cache.is_empty())
	assert(scene.enemy_portrait("swift")==f.enemy_texture("swift"))
	assert(scene.enemy_portrait("binder")==f.enemy_texture("binder"))
	assert(f.enemy_pose_cache.is_empty())
	scene.launch.pressed.emit()
	assert(scene.battle.wave==1 and scene.battle.phase=="wave")
	var expected:Dictionary={}
	for kind in scene.battle.queue:
		if f.ENEMY_POSE_PREFIX.has(kind):expected[kind]=true
		if kind=="shield":expected["shield_unwarded"]=true
	assert(f.enemy_pose_cache.size()==expected.size() and expected.size()<f.ENEMY_POSE_PREFIX.size())
	for key in expected:assert(f.enemy_pose_cache.has(key) and f.enemy_pose_cache[key].size()==4)
	var first:Texture2D=f.enemy_walk_texture({"type":"binder","progress":0.0})
	var fourth:Texture2D=f.enemy_walk_texture({"type":"binder","progress":0.4})
	assert(first!=fourth and first==scene.enemy_portrait("binder"))
	assert(f.enemy_pose_cache.binder.size()==4)
	assert(f.enemy_walk_texture({"type":"binder","progress":0.4})==fourth)
	f.prepare_enemy_wave(["shield"])
	assert(f.enemy_pose_cache.shield.size()==4 and f.enemy_pose_cache.shield_unwarded.size()==4)
	assert(f.enemy_walk_texture({"type":"shield","progress":0.2,"shield":0.0})==f.SENTINEL_UNWARDED_WALK[1])
	scene.show_menu();scene.start(0,false,true);await process_frame
	assert(scene.field.enemy_pose_cache.is_empty())
	print("NATIVE_ENEMY_POSE_CACHE PASS portraits stay lightweight, real queue prewarming, lazy summoned family and shield change, new battle releases cache")
	quit()
