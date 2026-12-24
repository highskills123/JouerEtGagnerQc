extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	var b=scene.battle
	assert(b.begin_wave())
	scene.update_hud()
	var before:int=scene.hud_update_count
	for i in range(8):b.step(0.01)
	assert(scene.hud_update_count==before)
	for i in range(6):b.step(0.01)
	assert(scene.hud_update_count>before and scene.hud_update_count<=before+2)
	var previous:int=scene.hud_update_count
	b.lives-=1
	b.changed.emit()
	assert(scene.hud_update_count==previous+1 and scene.hud_values.SHRINE.text=="14/15")
	b.skill_cd=0.3
	b.changed.emit()
	assert(scene.skill_button.disabled)
	b.skill_cd=0.0
	b.changed.emit()
	assert(not scene.skill_button.disabled)
	print("NATIVE_HUD_REFRESH PASS budget for unchanged visual ticks and immediate life/skill state")
	quit()
