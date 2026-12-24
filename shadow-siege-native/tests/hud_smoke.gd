extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene)
	await process_frame
	scene.start(0);await process_frame
	assert(scene.hud_values.size()==4 and scene.hud_values.WAVE.text=="0/10")
	assert(scene.hud_values.GOLD.text==str(scene.battle.gold))
	assert(scene.hud_values.SHRINE.text=="15/15")
	assert(scene.battle_menu_button.size.x<200 and scene.hud.size.x>500)
	assert(scene.title_label.get_global_rect().end.y<=scene.get_viewport_rect().end.y+1)
	for number in scene.hud_values.values():assert(number.get_global_rect().size.x>=65)
	scene._tile(Vector2i(1,1));assert(scene.hud_values.GOLD.text==str(scene.battle.gold))
	scene.launch.pressed.emit();assert(scene.hud_values.WAVE.text=="1/10")
	scene.battle.lives=3;scene.update_hud()
	assert(scene.hud_values.SHRINE.text=="3/15" and scene.hud_values.SHRINE.get_theme_color("font_color")==Color("#ff777f"))
	scene.pause_button.pressed.emit();assert(scene.hud_values.WAVE.text=="1/10")
	print("NATIVE_HUD PASS real wave/gold/shrine/KO panels, compact menu and critical shrine contrast")
	quit()
