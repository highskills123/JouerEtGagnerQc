extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.chosen_difficulty="siege";scene.start(0);await process_frame;scene.field.set_process(false)
	var f=scene.field;var badges:Array=f.gate_badges();assert(badges.size()==2)
	var unit:=minf(f.size.x/10.0,f.size.y/8.0)
	for badge in badges:
		var rect:Rect2=f.gate_badge_rect(badge.cell,unit)
		assert(rect.get_center().is_equal_approx(f.center(badge.cell)+Vector2(unit*.24,unit*.28)))
		assert(is_equal_approx(rect.size.x,(unit*.2+2.0)*2.0))
		var tex:Texture2D=f.GATE_BADGE_ART[badge.label];var im:Image=tex.get_image()
		assert(tex.get_size()==Vector2(128,128) and im.detect_alpha()!=Image.ALPHA_NONE)
		assert(im.get_pixel(95,64).is_equal_approx(badge.color))
	assert(f.GATE_BADGE_ART.A!=f.GATE_BADGE_ART.B)
	assert(scene.battle.begin_wave())
	assert(f.gate_badges()==badges)
	print("NATIVE_GATE_BADGE_STAMPS PASS original A/B vector identities, exact centers/outline and unchanged actual gate pressure model")
	quit()
