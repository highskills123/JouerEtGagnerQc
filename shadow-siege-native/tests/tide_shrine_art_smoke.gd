extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.campaign.unlocked=25
	for realm in [21,22,3,16,1]:
		scene.chosen_difficulty="siege";scene.start(realm);await process_frame
		var f=scene.field
		var b=scene.battle
		var tide:bool=realm in [21,22]
		var key:String="tide" if tide else ("frost" if realm==3 else ("ember" if realm==16 else "default"))
		assert(f.realm_portal_key==key and f.realm_shrine_key==key)
		assert(f.realm_shrine_art.get_size()==Vector2(768,768))
		if not tide:continue
		assert(f.realm_shrine_art.resource_path=="res://assets/tide-shrine-landmark-hd.webp")
		assert(f.realm_shrine_art!=f.realm_portal_art)
		var img:Image=f.realm_shrine_art.get_image()
		if img.is_compressed():img.decompress()
		assert(img.detect_alpha()!=Image.ALPHA_NONE and img.get_used_rect().size.y>500)
		assert(b.begin_wave())
		var before:int=b.lives
		b.spawn("scout",0);b.enemies[-1].progress=float(b.path.size())-1.01
		b.spawn("scout",1);b.enemies[-1].progress=float(b.alternate_path.size())-1.01
		b.step(.10)
		assert(b.lives<before and f.shrine_health_ratio()<1.0)
		assert(f.center(b.path[-1]).is_equal_approx(f.center(b.alternate_path[-1])))
		b.lives=2;assert(f.shrine_glow()==Color("#ff846e"))
	print("NATIVE_TIDE_SHRINE_ART PASS painted ocean sanctuary, actual two-lane damage, critical health and realm isolation")
	quit()
