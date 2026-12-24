extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame;await process_frame
	assert(scene.hud_icons.size()==4 and scene.hud_meters.size()==2)
	for key in scene.hud_icons:
		assert(scene.hud_icons[key].texture.get_width()==32)
	assert(scene.hud_meters.WAVE.value==0 and scene.hud_meters.SHRINE.value==1)
	assert(scene.field.size.y>=580 and scene.launch.size.y>=72)
	var b=scene.battle;assert(b.place(Vector2i(1,1),"blade"))
	assert(b.begin_wave());assert(scene.hud_meters.WAVE.value==0)
	for i in range(10000):
		b.step(0.05)
		if b.phase!="wave":break
	assert(b.phase=="build" and is_equal_approx(scene.hud_meters.WAVE.value,0.1))
	b.lives=3;scene.update_hud()
	assert(is_equal_approx(scene.hud_meters.SHRINE.value,0.2) and scene.hud_meters.SHRINE.get_theme_stylebox("fill").bg_color==Color("#ff777f"))
	print("NATIVE_HUD_ICONS PASS compact live meters, four original icons and critical shrine")
	quit()
