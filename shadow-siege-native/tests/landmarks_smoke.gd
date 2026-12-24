extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame
	scene.start(0);await process_frame
	var b=scene.battle
	assert(scene.field.shrine_health_ratio()==1.0 and scene.field.shrine_glow()==Color("#9de9e8"))
	b.lives=5;await process_frame
	assert(is_equal_approx(scene.field.shrine_health_ratio(),5.0/15.0) and scene.field.shrine_glow()==Color("#ff846e"))
	b.lives=0;await process_frame
	assert(scene.field.shrine_health_ratio()==0.0)
	for i in range(scene.catalog.maps.size()):
		var map:Dictionary=scene.catalog.maps[i]
		b=load("res://scripts/battle.gd").new(scene.catalog,i)
		scene.field.battle=b
		var route:PackedVector2Array=scene.field.route_geometry()
		assert(route.size()==map.path.size() and route[0]!=route[-1])
		assert(Rect2(Vector2.ZERO,scene.field.size).has_point(route[0]))
		assert(Rect2(Vector2.ZERO,scene.field.size).has_point(route[-1]))
		await process_frame
	print("NATIVE_LANDMARKS PASS 25 mapped entrance and shrine endpoints; actual shrine health and critical glow")
	quit()
