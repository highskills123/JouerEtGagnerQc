extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame;scene.field.set_process(false)
	var b=scene.battle;var audio=scene.combat_audio
	assert(b.begin_wave());b.spawn("tempest");scene.update_hud()
	var e:Dictionary=b.enemies[-1];assert(not scene.charge_cue_active and not audio.players.has("boss_charge"))
	b.hit(e,e.max_hp*.40,1.0,true);b.update_boss(e,.01);scene.update_hud()
	assert(e.tempest_charge>0.0 and scene.charge_cue_active and audio.players.has("boss_charge") and scene.boss_portrait.modulate!=Color.WHITE)
	var count:int=audio.played_total
	for i in range(8):scene.update_hud()
	assert(audio.played_total==count)
	b.tower_hit({"type":"frost","id":-1,"cell":Vector2i(0,3)},e,1.0)
	b.update_boss(e,.01);scene.update_hud()
	assert(e.tempest_charge==0.0 and not scene.charge_cue_active and scene.boss_portrait.modulate==Color.WHITE)
	assert(b.tempest_grounded==1 and b.phase=="wave")
	audio.stop_all();scene.queue_free();await process_frame;await create_timer(.5).timeout
	print("NATIVE_BOSS_CHARGE_CUE PASS actual threshold and interruption, one optional warning and live portrait feedback")
	quit()
