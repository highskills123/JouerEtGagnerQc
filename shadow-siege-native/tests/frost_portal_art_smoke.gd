extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false)
	scene.campaign.unlocked=25
	for realm in [1,3,15,17]:
		scene.chosen_difficulty="siege"
		scene.start(realm);await process_frame
		var field=scene.field
		var b=scene.battle
		assert(field.realm_index==realm)
		var frozen:bool=realm in [3,15]
		assert(field.realm_portal_key==("frost" if frozen else "default"))
		assert(field.realm_portal_art.get_width()==768 and field.realm_portal_art.get_height()==768)
		assert((field.realm_portal_art!=field.PORTAL_LANDMARK_HD)==frozen)
		if frozen:
			assert(field.realm_portal_art.resource_path=="res://assets/frost-portal-landmark-hd.webp")
			var img:Image=field.realm_portal_art.get_image()
			if img.is_compressed():img.decompress()
			assert(img.detect_alpha()!=Image.ALPHA_NONE and img.get_used_rect().size.y>500)
			assert(field.gate_badges().size()==2)
			var route_a:PackedVector2Array=field.route_geometry()
			assert(route_a.size()==b.path.size())
			var gate:Rect2=field.landmark_rect(field.center(b.path[0]),64.0)
			assert(gate.get_center().is_equal_approx(route_a[0]))
			assert(b.begin_wave())
			b.spawn("scout",0)
			b.spawn("scout",1)
			assert(b.enemies.size()>=2)
			assert(b.point(b.enemies[-2]).distance_to(Vector2(b.path[0]))<0.1)
			assert(b.point(b.enemies[-1]).distance_to(Vector2(b.alternate_path[0]))<0.1)
	print("NATIVE_FROST_PORTAL_ART PASS original alpha-painted frost gate, both winter realms and genuine dual lane spawn, ordinary gate restored")
	quit()
