extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame;scene.set_process(false);scene.field.set_process(false)
	var f=scene.field
	var points:PackedVector2Array=f.impact_spark_segments(Vector2(80,90),64,.8,7,8)
	var other:PackedVector2Array=f.impact_spark_segments(Vector2(180,70),40,.4,9,5)
	f.reset_impact_dot_batch()
	f.collect_impact_dots(points,64,.8)
	f.collect_impact_dots(other,40,.4)
	assert(f.impact_dot_positions.size()==13)
	for i in range(8):
		assert(f.impact_dot_positions[i]==points[i*2+1] and is_equal_approx(f.impact_dot_radii[i],maxf(1.0,64*.034*.8)) and is_equal_approx(f.impact_dot_alphas[i],.8))
	for i in range(5):
		assert(f.impact_dot_positions[i+8]==other[i*2+1] and is_equal_approx(f.impact_dot_radii[i+8],maxf(1.0,40*.034*.4)) and is_equal_approx(f.impact_dot_alphas[i+8],.4))
	f.update_impact_dot_mesh()
	assert(f.impact_dot_mesh.visible_instance_count==13)
	var mesh:MultiMesh=f.impact_dot_mesh
	f.reset_impact_dot_batch();f.update_impact_dot_mesh()
	assert(mesh.visible_instance_count==0 and f.impact_dot_positions.is_empty())
	f.collect_impact_dots(other,40,.4);f.update_impact_dot_mesh()
	assert(f.impact_dot_mesh==mesh and mesh.visible_instance_count==5)
	print("NATIVE_IMPACT_DOT_BATCH PASS exact live point centers/radii/alpha, one retained shared mesh, no stale dots")
	quit()
