extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame;scene.field.set_process(false)
	var b=scene.battle;var f=scene.field
	assert(b.place(Vector2i(1,1),"spirit"));assert(b.begin_wave());b.spawn("scout")
	var enemy:Dictionary=b.enemies[-1];enemy.progress=4.3
	var source:Dictionary=b.towers[0];var before:float=enemy.hp
	b.launch_arrow(source,enemy,13.0)
	assert(b.arrows.size()==1 and b.arrows[0].trace.size()==1)
	for i in range(6):
		enemy.progress+=.025
		b.update_arrows(.015)
		var arrow:Dictionary=b.arrows[0]
		assert(arrow.trace.size()<=4 and arrow.trace[-1]==arrow.position)
		var points:PackedVector2Array=f.projectile_wake_points(arrow)
		assert(points.size()==arrow.trace.size() and points[-1]==f.center(arrow.position))
		for j in range(points.size()):assert(points[j]==f.center(arrow.trace[j]))
		assert(enemy.hp==before)
		f.visual_quality="balanced";assert(f.projectile_wake_points(arrow).is_empty());f.visual_quality="cinematic"
	assert(f.projectile_wake_color(source)==Color("#f9d6a3"))
	b.guardian_skin_id="moon";assert(f.projectile_wake_color(source)==Color("#b6dfff"))
	b.update_arrows(1.0)
	assert(b.arrows.is_empty() and enemy.hp<before and b.attack_fx[-1].kind=="arrow_impact")
	print("NATIVE_REAL_PROJECTILE_WAKE PASS four real path samples, bounded tinted cinematic ribbon and actual impact-only damage, no Balanced wake")
	quit()
