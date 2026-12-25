extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame;scene.field.set_process(false)
	var b=scene.battle;var f=scene.field
	assert(b.begin_wave());b.spawn("empress")
	var boss:Dictionary=b.enemies[-1]
	assert(f.mirror_ward_visual(boss,[],50).is_empty())
	b.hit(boss,boss.max_hp*.48,1.0,true);b.update_boss(boss,.01)
	var guards:Array=b.mirror_guards(boss)
	assert(guards.size()==2 and f.visual_support_links().mirror[boss.id].size()==2)
	var strong:Dictionary=f.mirror_ward_visual(boss,guards,50)
	assert(strong.count==2 and strong.position==f.center(b.point(boss)))
	var actual_damage:float=boss.hp;b.hit(boss,8.0);assert(boss.hp<actual_damage)
	b.hit(guards[0],10000.0,1.0,true)
	guards=b.mirror_guards(boss);assert(guards.size()==1)
	var weak:Dictionary=f.mirror_ward_visual(boss,guards,50)
	assert(weak.count==1 and weak.alpha<strong.alpha and weak.extent==strong.extent)
	b.hit(guards[0],10000.0,1.0,true);b.update_boss(boss,.01)
	assert(boss.boss_phase==2 and b.mirror_guards(boss).is_empty())
	assert(f.mirror_ward_visual(boss,b.mirror_guards(boss),50).is_empty())
	var art:Image=f.MIRROR_WARD_PRISM.get_image()
	assert(art.get_size()==Vector2i(512,512) and art.get_pixel(256,256).a<.02)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_REAL_MIRROR_WARD_PRISM PASS actual reflection spawn, two/one ward strengths and precise disappearance, original transparent center")
	quit()
