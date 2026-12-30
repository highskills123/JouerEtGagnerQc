extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	var frames:Array[Texture2D]=scene.field.PRISM_CAST
	assert(frames.size()==4)
	var fingerprints:Dictionary={}
	for frame in frames:
		var image:=frame.get_image()
		if image.is_compressed():assert(image.decompress()==OK)
		assert(image.get_size()==Vector2i(768,768) and image.detect_alpha()!=Image.ALPHA_NONE)
		var hash:=HashingContext.new();hash.start(HashingContext.HASH_SHA256);hash.update(image.get_data())
		fingerprints[hash.finish().hex_encode()]=true
	assert(fingerprints.size()==4)
	var b=scene.battle
	assert(b.place(Vector2i(1,1),"prism"))
	var t:Dictionary=b.towers[0]
	assert(b.prism_pose(t)==0 and scene.field.guardian_attack_texture(t).resource_path.ends_with("prism-scribe-hd.webp"))
	assert(b.begin_wave())
	b.queue.clear();b.hero_attack_cd=100;b.spawn("shield")
	var e:Dictionary=b.enemies[0];e.hp=1000;e.shield=1000;e.progress=1.;e.freeze=5.
	b.step(.01)
	assert(b.prism_pose(t)==2 and e.shield<1000 and not b.prism_pulse(t).is_empty())
	assert(scene.field.guardian_attack_texture(t).resource_path.ends_with("prism-cast-hd-2.webp"))
	b.step(.15);assert(b.prism_pose(t)==3 and scene.field.guardian_attack_texture(t).resource_path.ends_with("prism-cast-hd-3.webp"))
	b.step(.20);assert(b.prism_pose(t)==0)
	var old_shield:float=e.shield
	while t.cooldown>.18:b.step(.05)
	assert(b.prism_pose(t)==1 and scene.field.guardian_attack_texture(t).resource_path.ends_with("prism-cast-hd-1.webp"))
	assert(e.shield==old_shield)
	while t.cooldown>0.001 and b.prism_pulse(t).is_empty():b.step(.025)
	assert(b.prism_pose(t)==2 and e.shield<old_shield)
	print("NATIVE_PRISM_CAST PASS four distinct 768px transparent sprites and real poses, directional beam at exact shield impact, normal cooldown unchanged")
	quit()
