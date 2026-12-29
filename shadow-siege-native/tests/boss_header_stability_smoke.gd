extends SceneTree
func _initialize()->void:call_deferred("run")
func settled()->void:
	await process_frame
	await process_frame
	await process_frame
func assert_fit(label:Label)->void:
	var font:=label.get_theme_font("font")
	var pixels:=label.get_theme_font_size("font_size")
	var lines:=label.text.split("\n")
	assert(lines.size()<=2)
	var line_height:=font.get_height(pixels)
	assert(line_height*lines.size()<=label.size.y+1)
	for line in lines:
		assert(font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x<=label.size.x+1)
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await settled()
	scene.set_process(false);scene.start(9,true);scene.field.set_process(false);await settled()
	var b=scene.battle
	var before:Rect2=scene.field_view.get_global_rect()
	assert(b.begin_wave());b.spawn("empress")
	var queen:Dictionary=b.enemies.back()
	scene.update_hud();await settled()
	assert(scene.field_view.get_global_rect().is_equal_approx(before));assert_fit(scene.boss_label)
	b.hit(queen,queen.max_hp*.45,1.0,true);b.update_boss(queen,.01);scene.update_hud();await settled()
	assert("REFLECTION WARD" in scene.boss_label.text and "2 remaining" in scene.boss_label.text)
	assert(scene.boss_label.text.contains("\n") and scene.boss_label.tooltip_text.contains(b.boss_status()))
	assert_fit(scene.boss_label);assert(scene.field_view.get_global_rect().is_equal_approx(before))
	scene.zoom_button.pressed.emit();await settled()
	var zoomed:Rect2=scene.field_view.get_global_rect();assert_fit(scene.boss_label)
	for guard in b.mirror_guards(queen):b.hit(guard,guard.max_hp*2,1.0,true)
	b.update_boss(queen,.01);scene.update_hud();await settled()
	assert(scene.field_view.get_global_rect().is_equal_approx(zoomed) and "ward broken" in scene.boss_label.text)
	assert_fit(scene.boss_label)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_BOSS_HEADER_STABILITY PASS real boss entrance, ward and break keep battlefield/touch bounds stable in normal and zoom views, all cue text fits")
	quit()
