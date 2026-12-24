extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	assert(scene.BATTLE_FRAME_ORNATE.get_width()==480 and scene.BATTLE_FRAME_ORNATE.get_height()==160)
	for button in [scene.battle_menu_button,scene.pause_button,scene.speed_button,scene.scout_button,scene.move_button,scene.skill_button]:
		var frame:StyleBoxTexture=button.get_theme_stylebox("normal")
		assert(frame.texture==scene.BATTLE_FRAME_ORNATE and frame.texture_margin_left>=20)
		assert(button.get_global_rect().size.y>=48)
	assert(scene.launch.get_theme_stylebox("normal") is StyleBoxFlat)
	assert(scene.hud_values.size()==4 and scene.field.get_global_rect().size.y>=500)
	scene._tile(Vector2i(1,1));assert(scene.upgrade_button.visible and scene.upgrade_button.get_theme_stylebox("normal") is StyleBoxTexture)
	scene.launch.pressed.emit();assert(scene.hud_values.WAVE.text=="1/10")
	scene.pause_button.pressed.emit();assert(scene.pause_button.text=="RESUME")
	print("NATIVE_BATTLE_HUD_FRAME PASS original nine-slice frames, intact tactile targets, gold launch and live controls")
	quit()
