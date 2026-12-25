extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);scene.launch.pressed.emit()
	scene.speed=3.0
	var before:int=scene.hud_update_count
	var steps:int=scene.advance_battle_clock(0.25)
	assert(steps==22 and scene.hud_update_count<=before+1)
	assert(scene.hud_values.GOLD.text==str(scene.battle.gold) and scene.hud_values.SHRINE.text=="%d/%d" % [scene.battle.lives,scene.battle.max_lives])
	assert(not scene.combat_frame_advancing and not scene.combat_hud_pending)
	var measured:Array[float]=[]
	for i in range(1,21):measured.append(float(i))
	var stats:Vector2=scene.field.frame_interval_stats(measured)
	assert(is_equal_approx(stats.x,10.5) and is_equal_approx(stats.y,19.0))
	print("NATIVE_COMBAT_FRAME_BUDGET PASS one HUD refresh per catch-up frame, real state preserved, deterministic mean/p95")
	quit()
