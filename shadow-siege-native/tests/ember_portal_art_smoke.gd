extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.campaign.unlocked=25
	for realm in [7,16,3,17]:
		scene.chosen_difficulty="siege";scene.start(realm);await process_frame
		var f=scene.field
		var b=scene.battle
		assert(f.realm_index==realm)
		var warm:bool=realm in [7,16]
		var key:String="ember" if warm else ("frost" if realm==3 else "default")
		assert(f.realm_portal_key==key)
		assert(f.realm_portal_art.get_width()==768)
		if warm:
			assert(f.realm_portal_art.resource_path=="res://assets/ember-portal-landmark-hd.webp")
			var img:Image=f.realm_portal_art.get_image()
			if img.is_compressed():img.decompress()
			assert(img.detect_alpha()!=Image.ALPHA_NONE and img.get_used_rect().size.y>500)
			assert(f.gate_badges().size()==2)
			assert(b.begin_wave())
			b.spawn("scout",0);b.spawn("scout",1)
			assert(b.point(b.enemies[-2]).is_equal_approx(Vector2(b.path[0])))
			assert(b.point(b.enemies[-1]).is_equal_approx(Vector2(b.alternate_path[0])))
	print("NATIVE_EMBER_PORTAL_ART PASS original molten-glass gate in two real realms, dual lane, frost/default isolation")
	quit()
