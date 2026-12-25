extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.campaign.unlocked=25
	for realm in [0,3,15,16]:
		scene.chosen_difficulty="siege";scene.start(realm);await process_frame
		var f=scene.field
		var b=scene.battle
		var frozen:bool=realm in [3,15]
		assert(f.realm_shrine_key==("frost" if frozen else "default"))
		assert(f.realm_shrine_art.get_width()==768 and f.realm_shrine_art.get_height()==768)
		assert((f.realm_shrine_art!=f.SHRINE_LANDMARK_HD)==frozen)
		if not frozen:continue
		assert(f.realm_shrine_art.resource_path=="res://assets/frost-shrine-landmark-hd.webp")
		var img:Image=f.realm_shrine_art.get_image()
		if img.is_compressed():img.decompress()
		assert(img.detect_alpha()!=Image.ALPHA_NONE and img.get_used_rect().size.y>500)
		assert(f.shrine_health_ratio()==1.0)
		assert(b.begin_wave())
		var before:int=b.lives
		b.spawn("scout",1)
		b.enemies[-1].progress=float(b.alternate_path.size())-1.01
		b.step(.10)
		assert(b.lives<before and f.shrine_health_ratio()<1.0)
		assert(f.landmark_rect(f.center(b.path[-1]),64.0).get_center().is_equal_approx(f.center(b.alternate_path[-1])))
		b.lives=2;assert(f.shrine_glow()==Color("#ff846e"))
	print("NATIVE_FROST_SHRINE_ART PASS winter sanctuary, true shrine damage, critical integrity ring and default isolation")
	quit()
