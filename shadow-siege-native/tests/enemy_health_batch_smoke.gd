extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame
	var b=scene.battle;var f=scene.field
	assert(b.begin_wave());b.spawn("scout")
	var e:Dictionary=b.enemies[0]
	var pos:Vector2=f.center(b.point(e));var unit:=60.0
	var full:Array[Dictionary]=f.enemy_health_entries(pos,unit,e)
	assert(full.size()==2 and full[0].rect.is_equal_approx(full[1].rect))
	assert(full[0].color==Color("#271e35") and full[1].color==Color("#79ebb0"))
	var before:float=e.hp
	b.hit(e,before*.5,1.0)
	var partial:Array[Dictionary]=f.enemy_health_entries(pos,unit,e)
	assert(partial.size()==2 and is_equal_approx(partial[1].rect.size.x,partial[0].rect.size.x*.5))
	assert(partial[1].rect.position==partial[0].rect.position and partial[1].rect.size.y==4)
	f.update_enemy_health_mesh(partial)
	assert(f.enemy_health_mesh.visible_instance_count==2)
	b.hit(e,before,1.0)
	var zero:Array[Dictionary]=f.enemy_health_entries(pos,unit,e)
	assert(zero.size()==1 and zero[0].color==Color("#271e35"))
	var many:Array[Dictionary]=[]
	for i in range(35):
		b.spawn("scout")
		many.append_array(f.enemy_health_entries(f.center(b.point(b.enemies[-1])),unit,b.enemies[-1]))
	f.update_enemy_health_mesh(many)
	assert(f.enemy_health_mesh.visible_instance_count==70 and f.enemy_health_capacity>=70)
	many.clear();f.update_enemy_health_mesh(many)
	assert(f.enemy_health_mesh.visible_instance_count==0)
	print("NATIVE_ENEMY_HEALTH_BATCH PASS actual damaged HP fraction, exact bar geometry, instance growth and reset")
	quit()
