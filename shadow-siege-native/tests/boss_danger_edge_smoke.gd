extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame;scene.set_process(false)
	for quality in ["cinematic","balanced"]:
		scene.show_menu();await process_frame;await process_frame
		scene.visual_quality=quality;scene.start(0);await process_frame;await process_frame;scene.field.set_process(false)
		var b=scene.battle
		assert(b.begin_wave());b.spawn("tempest");scene.update_hud()
		var e:Dictionary=b.enemies[-1]
		assert(not scene.boss_danger_edge.visible and scene.boss_danger_edge.mouse_filter==Control.MOUSE_FILTER_IGNORE)
		b.hit(e,e.max_hp*.40,1.0,true);b.update_boss(e,.01);scene.update_hud()
		assert(e.tempest_charge>0.0 and scene.boss_danger_edge.visible==(quality=="cinematic"))
		if quality=="cinematic":
			var alpha:float=scene.boss_danger_edge.modulate.a
			b.update_boss(e,.4);scene.update_hud()
			assert(scene.boss_danger_edge.modulate.a>alpha and e.tempest_charge>0.0)
		b.tower_hit({"type":"frost","id":-1,"cell":Vector2i(0,3)},e,1.0);b.update_boss(e,.01);scene.update_hud()
		assert(e.tempest_charge==0.0 and not scene.boss_danger_edge.visible and b.tempest_grounded==1)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.45).timeout
	print("NATIVE_BOSS_DANGER_EDGE PASS actual telegraph and urgency, immediate interruption reset, Balanced and touch preserved")
	quit()
