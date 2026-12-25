extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.campaign.unlocked=25
	for realm in [0,1,3,16,21]:
		scene.chosen_difficulty="siege";scene.start(realm);await process_frame
		var f=scene.field
		var b=scene.battle
		var key:String="sakura" if realm==0 else ("frost" if realm==3 else ("ember" if realm==16 else ("tide" if realm==21 else "default")))
		assert(f.realm_shrine_key==key and f.realm_portal_key==key and f.realm_shrine_art.get_size()==Vector2(768,768))
		if realm!=0:continue
		assert(f.realm_shrine_art.resource_path.ends_with("sakura-shrine-landmark-hd.webp"))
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
	print("NATIVE_SAKURA_SHRINE_ART PASS original blossom reliquary, actual damage from both lanes and critical health")
	quit()
