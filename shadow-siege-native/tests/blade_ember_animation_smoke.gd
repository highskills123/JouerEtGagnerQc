extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	assert(scene.campaign.record_win(0,15,15))
	assert(scene.campaign.equip_skin("guardian","ember"))
	scene.start(0);await process_frame
	var b=scene.battle
	assert(b.guardian_skin_id=="ember")
	assert(b.place(Vector2i(1,1),"blade") and b.begin_wave())
	b.queue.clear();b.hero_attack_cd=100;b.spawn("scout")
	var e:Dictionary=b.enemies[0];e.progress=1.0;e.hp=1000;e.max_hp=1000;e.freeze=5.0
	var t:Dictionary=b.towers[0]
	b.step(0.01);assert(b.blade_frame(t.id)==0 and e.hp==1000)
	assert(scene.field.guardian_attack_texture(t).resource_path.ends_with("blade-ember-swing-0.webp"))
	b.step(.10);assert(b.blade_frame(t.id)==1 and e.hp==1000 and scene.field.guardian_attack_texture(t).resource_path.ends_with("blade-ember-swing-1.webp"))
	b.step(.05);assert(e.hp<1000 and b.attack_fx.any(func(f):return f.kind=="sword_impact"))
	b.step(.08);assert(b.blade_frame(t.id)==2 and scene.field.guardian_attack_texture(t).resource_path.ends_with("blade-ember-swing-2.webp"))
	b.step(.08);assert(b.blade_frame(t.id)==3 and scene.field.guardian_attack_texture(t).resource_path.ends_with("blade-ember-swing-3.webp"))
	b.step(.08);assert(b.blade_frame(t.id)==-1 and scene.field.guardian_attack_texture(t)==scene.field.PAINTED_BLADE_EMBER)
	var hashes:Dictionary={}
	for tex in scene.field.BLADE_EMBER_SWING:
		var img:Image=tex.get_image()
		if img.is_compressed():img.decompress()
		assert(img.detect_alpha()!=Image.ALPHA_NONE and tex.get_width()==768 and tex.get_height()==768)
		hashes[hash(img.get_data())]=true
	assert(hashes.size()==4 and not scene.field.guardian_pose_cache.has("blade"))
	print("NATIVE_BLADE_EMBER_ANIMATION PASS equipped real Ember costume, four distinct original 768px poses, synchronized actual impact, no generic recolor")
	quit()
