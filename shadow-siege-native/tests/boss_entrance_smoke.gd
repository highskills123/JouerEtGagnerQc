extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame;scene.field.set_process(false)
	var b=scene.battle
	assert(not scene.boss_portrait.visible and scene.introduced_boss_id==-1)
	await process_frame;await process_frame
	var view_before:Vector2=scene.field_view.size
	assert(b.begin_wave());b.spawn("boss")
	scene.update_hud()
	await process_frame;await process_frame
	assert(scene.field_view.size==view_before)
	var info:Dictionary=b.boss_meter_data()
	assert(info.type=="boss" and scene.boss_portrait.visible and scene.introduced_boss_id==info.id)
	assert(scene.boss_portrait.texture==scene.enemy_portrait("boss") and scene.boss_label.text.begins_with("BOSS • "))
	assert(b.phase=="wave" and b.enemies.size()==1 and b.enemies[0].hp==b.enemies[0].max_hp)
	b.elapsed=scene.boss_intro_until+.1;scene.update_hud()
	assert(scene.boss_portrait.visible and not scene.boss_label.text.begins_with("BOSS • "))
	b.spawn("sphinx");scene.update_hud()
	assert(scene.introduced_boss_id==info.id)
	b.hit(b.enemies[0],100000.0,1.0,true);scene.update_hud()
	assert(scene.boss_portrait.visible and scene.boss_portrait.texture==scene.enemy_portrait("sphinx"))
	assert(scene.introduced_boss_id!=info.id and scene.boss_label.text.begins_with("BOSS • "))
	b.hit(b.enemies[1],100000.0,1.0,true);scene.update_hud()
	assert(not scene.boss_portrait.visible)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.5).timeout
	print("NATIVE_BOSS_ENTRANCE PASS first genuine living boss, illustrated portrait, bounded arrival badge and next boss identity with no pause or damage interference")
	quit()
