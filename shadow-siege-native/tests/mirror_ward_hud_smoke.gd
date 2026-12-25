extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(9,true);await process_frame;scene.field.set_process(false)
	var b=scene.battle
	assert(b.begin_wave())
	for i in range(1600):
		b.step(.025)
		if b.enemies.any(func(e):return e.type=="empress"):break
	var empress:Dictionary={}
	for e in b.enemies:
		if e.type=="empress":empress=e;break
	assert(not empress.is_empty() and b.boss_meter_data().mirror_guards==0)
	scene.update_hud();assert(scene.boss_charge_meter.visible and not scene.boss_mirror_ward.visible)
	b.hit(empress,empress.max_hp*.45,1.0,true);b.update_boss(empress,.01)
	scene.update_hud()
	assert(b.boss_meter_data().mirror_guards==2 and scene.boss_mirror_ward.visible and not scene.boss_charge_meter.visible)
	assert(scene.boss_mirror_segments[0].value==1.0 and scene.boss_mirror_segments[1].value==1.0)
	var height:float=scene.boss_meter_row.get_combined_minimum_size().y
	var guards:Array=b.mirror_guards(empress)
	b.hit(guards[0],guards[0].max_hp*2,1.0,true);b.update_boss(empress,.01);scene.update_hud()
	assert(b.boss_meter_data().mirror_guards==1 and scene.boss_mirror_segments[0].value==1.0 and scene.boss_mirror_segments[1].value==0.0)
	b.hit(guards[1],guards[1].max_hp*2,1.0,true);b.update_boss(empress,.01);scene.update_hud()
	assert(b.boss_meter_data().mirror_guards==0 and not scene.boss_mirror_ward.visible and scene.boss_charge_meter.visible)
	assert(scene.boss_meter_row.get_combined_minimum_size().y==height)
	assert(scene.boss_mirror_segments[0].value==0.0 and scene.boss_mirror_segments[1].value==0.0)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_MIRROR_WARD_HUD PASS actual 2-to-1-to-0 linked guards render compact segmented ward meter with unchanged field height")
	quit()
