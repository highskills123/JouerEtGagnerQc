extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame
	var b=scene.battle;var f=scene.field
	b.gold=10000
	assert(b.place(Vector2i(1,1),"blade"))
	assert(b.place(Vector2i(2,1),"frost"))
	var entries:Array[Dictionary]=f.guardian_base_entries(64.0)
	assert(entries.size()==2)
	for i in range(entries.size()):
		var t:Dictionary=b.towers[i]
		var anchor:Vector2=f.center(Vector2(t.cell))+Vector2(0,64*.24)
		assert(entries[i].rect.is_equal_approx(f.contact_shadow_rect(anchor,64*.38,1.0)))
		assert(entries[i].color==Color(str(b.data.towers[t.type].color),.82))
	f.update_guardian_base_meshes(entries)
	assert(f.guardian_base_shadow_mesh.visible_instance_count==2 and f.guardian_base_ring_mesh.visible_instance_count==2)
	var count:int=f.guardian_base_updates
	for i in range(40):f.update_guardian_base_meshes(f.guardian_base_entries(64.0))
	assert(f.guardian_base_updates==count)
	f.size+=Vector2(60,60)
	f.update_guardian_base_meshes(f.guardian_base_entries(64.0))
	assert(f.guardian_base_updates==count+1)
	assert(b.sell(Vector2i(1,1)))
	f.update_guardian_base_meshes(f.guardian_base_entries(64.0))
	assert(f.guardian_base_ring_mesh.visible_instance_count==1)
	assert(b.sell(Vector2i(2,1)))
	f.update_guardian_base_meshes(f.guardian_base_entries(64.0))
	assert(f.guardian_base_ring_mesh.visible_instance_count==0)
	print("NATIVE_GUARDIAN_BASE_BATCH PASS actual tower colors and anchors, retained instances, resize and sale")
	quit()
