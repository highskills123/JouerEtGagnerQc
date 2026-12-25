extends SceneTree
func _initialize()->void:call_deferred("run")
func verify(f,slot:String,cell:Vector2i,radius:float,segments:int)->void:
	var points:PackedVector2Array=f.aim_ring_points(slot,cell,radius,segments)
	assert(points.size()==segments+1)
	for i in range(segments+1):
		var a:=TAU*float(i)/float(segments)
		var expected:Vector2=f.center(Vector2(cell))+Vector2(cos(a)*f.size.x/10,sin(a)*f.size.y/8)*radius
		assert(points[i].is_equal_approx(expected))
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame
	var f=scene.field
	var b=scene.battle
	var cell:=Vector2i(2,3);var base_count:int=f.aim_ring_builds
	verify(f,"skill",cell,b.SKILL_RADIUS,40);verify(f,"range",cell,2.1,64)
	var built:int=f.aim_ring_builds
	assert(built==base_count+2)
	for i in range(40):
		verify(f,"skill",cell,b.SKILL_RADIUS,40);verify(f,"range",cell,2.1,64)
	assert(f.aim_ring_builds==built)
	verify(f,"range",Vector2i(3,3),2.1,64)
	verify(f,"range",Vector2i(3,3),2.5,64)
	assert(f.aim_ring_builds==built+2)
	f.size+=Vector2(80,80)
	verify(f,"skill",cell,b.SKILL_RADIUS,40);verify(f,"range",cell,2.1,64)
	assert(f.aim_ring_builds==built+4)
	assert(b.begin_wave());b.spawn("scout")
	f.interaction_mode="skill";f.set_skill_preview(Vector2i(b.path[0]))
	assert(f.skill_preview_count()==int(b.skill_target_counts().get(f.skill_preview_cell,0)))
	b.enemies[-1].progress=4.0
	assert(f.skill_preview_count()==int(b.skill_target_counts().get(f.skill_preview_cell,0)))
	assert(f.aim_ring_cache.size()==2)
	print("NATIVE_AIM_RING_CACHE PASS exact local geometry, reuse, scale invalidation and live reticle counts")
	quit()
