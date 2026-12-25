extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame
	var b=scene.battle;var f=scene.field
	assert(b.begin_wave())
	for kind in ["scout","shield","armor","boss","swift","shaman","phantom"]:
		if b.data.enemies.has(kind):b.spawn(kind)
	var entries:Array[Rect2]=f.enemy_shadow_entries(64.0)
	var expected:=0
	for e in b.enemies:
		if not e.type in f.SHADOWED_ENEMIES:continue
		var pos:Vector2=f.center(b.point(e))
		assert(entries[expected].is_equal_approx(f.contact_shadow_rect(pos+Vector2(0,64*.32),64*.31,.35)))
		expected+=1
	assert(entries.size()==expected and expected>=5)
	f.update_enemy_shadow_mesh(entries)
	assert(f.enemy_shadow_mesh.visible_instance_count==entries.size())
	# Actual movement shifts the same local shadow footprint.
	b.enemies[0].progress=.5
	var moved:Array[Rect2]=f.enemy_shadow_entries(64.0)
	assert(moved[0].position!=entries[0].position and moved[0].size==entries[0].size)
	var first:MultiMesh=f.enemy_shadow_mesh
	for i in range(25):b.spawn("scout")
	var many:Array[Rect2]=f.enemy_shadow_entries(64.0);f.update_enemy_shadow_mesh(many)
	assert(f.enemy_shadow_mesh.visible_instance_count==many.size() and f.enemy_shadow_capacity>=many.size())
	assert(first!=f.enemy_shadow_mesh)
	b.enemies.clear();f.update_enemy_shadow_mesh(f.enemy_shadow_entries(64.0))
	assert(f.enemy_shadow_mesh.visible_instance_count==0)
	print("NATIVE_ENEMY_SHADOW_BATCH PASS real moving positions, exact footprint, instance growth and empty reset")
	quit()
