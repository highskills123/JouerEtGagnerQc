extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame;scene.field.set_process(false)
	var b=scene.battle;var f=scene.field
	assert(b.place(Vector2i(1,1),"spirit") and b.begin_wave());b.spawn("scout")
	var enemy:Dictionary=b.enemies[-1];enemy.progress=1.5;b.launch_arrow(b.towers[0],enemy,12)
	var first:Dictionary=b.arrows[0]
	assert(f.projectile_flight_direction(first).is_equal_approx((f.center(first.target)-f.center(first.origin)).normalized()))
	b.update_arrows(.03);enemy.progress=7.0;b.update_arrows(.03)
	var arrow:Dictionary=b.arrows[0]
	var actual:Vector2=(f.center(arrow.position)-f.center(arrow.previous)).normalized()
	assert(f.projectile_flight_direction(arrow).is_equal_approx(actual))
	assert(actual.distance_to((f.center(arrow.target)-f.center(arrow.origin)).normalized())>.01)
	var hp:float=enemy.hp
	b.update_arrows(1.0);assert(b.arrows.is_empty() and enemy.hp<hp)
	assert(f.projectile_flight_direction({"origin":Vector2.ONE,"target":Vector2.ONE,"position":Vector2.ONE})==Vector2.RIGHT)
	print("NATIVE_PROJECTILE_ACTUAL_HEADING PASS real moving-target displacement, stable launch fallback and unchanged impact")
	quit()
