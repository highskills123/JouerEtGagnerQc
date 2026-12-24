extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame
	scene.start(0);await process_frame
	var field=scene.field
	for idx in range(scene.catalog.maps.size()):
		field.battle=load("res://scripts/battle.gd").new(scene.catalog,idx)
		var points:PackedVector2Array=field.route_geometry()
		var width:float=minf(field.size.x/10,field.size.y/8)*0.72
		var seams:Array=field.route_stone_seams(width)
		assert(seams.size()==(points.size()-1)*2)
		for i in range(seams.size()):
			var segment:int=i/2
			var seam:PackedVector2Array=seams[i]
			var forward:Vector2=(points[segment+1]-points[segment]).normalized()
			assert(absf(forward.dot((seam[1]-seam[0]).normalized()))<0.001)
			assert(is_equal_approx(seam[0].distance_to(seam[1]),width*0.84))
		await process_frame
	print("NATIVE_STONE_ROUTE PASS all 25 routes, perpendicular cut-stone joints and width invariants")
	quit()
