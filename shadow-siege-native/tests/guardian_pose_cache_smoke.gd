extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	var f=scene.field
	var b=scene.battle
	assert(f.guardian_pose_cache.is_empty())
	assert(scene.guardian_portrait("spirit")==f.guardian_texture("spirit"))
	assert(f.guardian_pose_cache.is_empty())
	assert(b.place(Vector2i(1,1),"blade"))
	var blade:Dictionary=b.tower_at(Vector2i(1,1))
	assert(f.guardian_attack_texture(blade)==f.guardian_texture("blade"))
	assert(f.guardian_pose_cache.has("blade") and f.guardian_pose_cache.blade.size()==4)
	assert(not f.guardian_pose_cache.has("prism"))
	assert(b.place(Vector2i(2,1),"spirit"))
	var spirit:Dictionary=b.tower_at(Vector2i(2,1))
	assert(f.guardian_attack_texture(spirit)==f.guardian_texture("spirit"))
	assert(f.guardian_pose_cache.size()==2 and f.guardian_pose_cache.spirit.size()==4)
	var frames:Array[Texture2D]=f.guardian_pose_family("spirit")
	assert(frames[0].resource_path.ends_with("spirit-draw-0.webp") and frames[3].resource_path.ends_with("spirit-draw-3.webp"))
	assert(f.guardian_pose_family("spirit")==frames and f.guardian_pose_cache.size()==2)
	scene.show_menu();scene.start(0,false,true);await process_frame
	assert(scene.field.guardian_pose_cache.is_empty())
	print("NATIVE_GUARDIAN_POSE_CACHE PASS distinct actually deployed attack sets warmed before combat, menu portraits lightweight, fresh battle releases cache")
	quit()
