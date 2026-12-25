extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	var f=scene.field
	assert(f.AMBIENT_STAMPS.size()==5)
	for motif in f.AMBIENT_STAMPS:
		var tex:Texture2D=f.AMBIENT_STAMPS[motif]
		assert(tex.get_size()==Vector2(64,64))
		var img:=tex.get_image()
		assert(img.get_used_rect().has_area() and img.detect_alpha()!=Image.ALPHA_NONE)
	var gold:int=scene.battle.gold
	f.update_ambient_mesh(1.0)
	var mesh:MultiMesh=f.ambient_mesh
	assert(mesh.instance_count==12 and mesh.visible_instance_count==12 and mesh.use_colors)
	for realm in range(25):
		f.realm_index=realm
		assert(f.AMBIENT_STAMPS.has(f.ambient_stamp_kind()))
		f.update_ambient_mesh(2.0)
		assert(f.ambient_mesh==mesh)
	f.visual_quality="balanced";f.update_ambient_mesh(2.0)
	assert(mesh.visible_instance_count==4 and mesh.instance_count==12)
	f.visual_quality="cinematic";f.update_ambient_mesh(3.0)
	assert(mesh.visible_instance_count==12 and f.ambient_mesh==mesh)
	assert(scene.battle.gold==gold and scene.battle.wave==0)
	print("NATIVE_AMBIENT_BATCH PASS five transparent art stamps, one reusable 12-instance mesh, quality budgets and battle untouched")
	quit()
