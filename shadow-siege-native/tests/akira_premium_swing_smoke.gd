extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	for i in range(15):assert(scene.campaign.record_win(i,15,15))
	for skin in ["moon","solar","lotus"]:
		assert(scene.campaign.equip_skin("hero",skin))
		scene.chosen_hero="akira";scene.start(0);await process_frame
		var b=scene.battle
		var f=scene.field
		assert(b.hero_skin_id==skin and f.active_pose_count()==4)
		assert(b.begin_wave())
		b.queue.clear();b.spawn("scout")
		var foe:Dictionary=b.enemies[0];foe.progress=1.0;foe.hp=1000;foe.max_hp=1000;foe.freeze=3.0
		b.hero_cell=b.point(foe).round()
		var seen:Dictionary={}
		for i in range(24):
			b.step(0.025)
			var frame:int=b.swing_frame()
			if frame>=0:
				var texture:Texture2D=f.hero_attack_texture()
				var prefix:String="akira-"+skin+"-swing-" if skin in ["moon","solar"] else "akira-swing-"
				assert(texture.resource_path.ends_with(prefix+str(frame)+".webp"))
				seen[frame]=true
		assert(seen.size()==4 and foe.hp<1000)
		var poses:Array[Texture2D]=f.AKIRA_MOON_SWING if skin=="moon" else f.AKIRA_SOLAR_SWING if skin=="solar" else f.AKIRA_SWING
		var hashes:Dictionary={}
		for tex in poses:
			var img:Image=tex.get_image()
			if img.is_compressed():img.decompress()
			assert(img.detect_alpha()!=Image.ALPHA_NONE and tex.get_width()==768 and tex.get_height()==768)
			hashes[hash(img.get_data())]=true
		assert(hashes.size()==4)
		scene.show_menu();await process_frame
	print("NATIVE_AKIRA_PREMIUM_SWING PASS actual Moonlight and Solar four painted poses, tinted variants animate too, real hit and one active costume frame set")
	quit()
