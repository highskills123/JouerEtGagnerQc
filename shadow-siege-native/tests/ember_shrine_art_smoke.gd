extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.campaign.unlocked=25
	for realm in [7,16,3,17]:
		scene.chosen_difficulty="siege";scene.start(realm);await process_frame
		var f=scene.field
		var b=scene.battle
		var warm:bool=realm in [7,16]
		var key:String="ember" if warm else ("frost" if realm==3 else "default")
		assert(f.realm_shrine_key==key and f.realm_portal_key==key)
		assert(f.realm_shrine_art.get_width()==768)
		if not warm:continue
		assert(f.realm_shrine_art.resource_path=="res://assets/ember-shrine-landmark-hd.webp")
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
	print("NATIVE_EMBER_SHRINE_ART PASS actual molten sanctuary, both lane leaks and critical health, isolated realm art")
	quit()
