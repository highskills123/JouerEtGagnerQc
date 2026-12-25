extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	for i in range(3):assert(scene.campaign.record_win(i,15,15))
	assert(scene.campaign.equip_skin("hero","moon"))
	scene.chosen_hero="sora";scene.start(0);await process_frame;scene.set_process(false);scene.field.set_process(false)
	var b=scene.battle;var f=scene.field
	assert(b.hero_id=="sora" and b.hero_skin_id=="moon" and f.hero_relocation_frames.is_empty())
	assert(b.move_hero(Vector2i(b.path[0])) and b.hero_cell==b.path[0])
	assert(f.hero_relocation_facing()==-1.0)
	var hashes:Dictionary={}
	for i in range(4):
		assert(f.hero_relocation_pose()==i)
		var art:Texture2D=f.hero_relocation_texture()
		assert(art.resource_path.ends_with("sora-relocate-%d.webp" % i) and art.get_size()==Vector2(768,768))
		var img:Image=art.get_image()
		if img.is_compressed():img.decompress()
		assert(img.detect_alpha()!=Image.ALPHA_NONE and img.get_used_rect().size.y>350)
		hashes[hash(img.get_data())]=true
		assert(b.hero_cell==b.path[0] and b.attack_fx.is_empty())
		b.tick_fx(.11)
	assert(hashes.size()==4 and f.hero_relocation_pose()==-1 and f.hero_relocation_skin=="sora")
	b.hero_cd=0.0;assert(b.move_hero(Vector2i(b.path[1])))
	assert(f.hero_relocation_pose()==0)
	assert(b.begin_wave());b.step(.025)
	for i in range(8):
		if b.sora_pose()>0:break
		b.step(.025)
	assert(b.sora_pose()>0 and f.hero_relocation_pose()==-1)
	assert(f.hero_attack_texture()==f.SORA_STRIKE[b.sora_pose()])
	print("NATIVE_SORA_RELOCATION_POSES PASS original four wind dancer movement frames, correct hero/skin tint, exact destination and dual blade strike priority")
	quit()
