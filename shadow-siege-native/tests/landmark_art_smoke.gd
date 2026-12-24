extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.chosen_difficulty="siege";scene.start(0);await process_frame
	var f=scene.field
	for texture in [f.PORTAL_LANDMARK_HD,f.SHRINE_LANDMARK_HD]:
		assert(texture.get_width()==768 and texture.get_height()==768)
		var img:Image=texture.get_image()
		if img.is_compressed():img.decompress()
		assert(img.detect_alpha()!=Image.ALPHA_NONE and img.get_used_rect().size.x>400)
	assert(f.gate_badges().size()==2 and is_equal_approx(f.shrine_health_ratio(),1.0))
	scene.battle.lives=2
	assert(f.shrine_health_ratio()<0.35 and f.shrine_glow()==Color("#ff846e"))
	var pos:=Vector2(40,40)
	var rect:Rect2=f.landmark_rect(pos,64.0)
	assert(rect.get_center().is_equal_approx(pos) and rect.size.x<70)
	print("NATIVE_LANDMARK_ART PASS transparent painted props, authentic shrine health and dual entrances")
	quit()
