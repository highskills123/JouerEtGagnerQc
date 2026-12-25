extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	for i in range(4):assert(scene.campaign.record_win(i,15,15))
	scene.start(0);await process_frame;scene.set_process(false)
	var b=scene.battle;var f=scene.field
	assert(b.place(Vector2i(1,1),"glacier"))
	var t:Dictionary=b.towers[0]
	assert(b.glacier_pose(t)==0 and scene.guardian_portrait("glacier")==f.guardian_attack_texture(t))
	var textures:Array[Texture2D]=f.guardian_pose_family("glacier")
	assert(textures.size()==4)
	var hashes:Dictionary={}
	for art in textures:
		assert(art.get_size()==Vector2(640,640))
		var img:Image=art.get_image()
		if img.is_compressed():img.decompress()
		assert(img.detect_alpha()!=Image.ALPHA_NONE and img.get_used_rect().size.y>430)
		hashes[hash(img.get_data())]=true
	assert(hashes.size()==4)
	assert(b.begin_wave());b.queue.clear();b.hero_attack_cd=100
	b.spawn("scout")
	var e:Dictionary=b.enemies[0];e.hp=1000;e.progress=1.0;e.freeze=5.0
	assert(not b.target_for(t).is_empty())
	var damage:float=float(b.data.towers.glacier.damage)*float(b.data.towers.glacier.chilledBonus)
	b.step(.01)
	assert(is_equal_approx(1000-e.hp,damage) and b.glacier_pose(t)==2)
	assert(f.guardian_attack_texture(t)==textures[2] and b.glacier_pulse(t).target==b.point(e))
	b.step(.20);assert(b.glacier_pose(t)==3 and f.guardian_attack_texture(t)==textures[3])
	b.step(.20);assert(b.glacier_pose(t)==0)
	var hp:float=e.hp
	while t.cooldown>.18:b.step(.05)
	assert(b.glacier_pose(t)==1 and f.guardian_attack_texture(t)==textures[1] and e.hp==hp)
	for i in range(30):
		b.step(.025)
		if not b.glacier_pulse(t).is_empty():break
	assert(b.glacier_pose(t)==2 and is_equal_approx(hp-e.hp,damage))
	print("NATIVE_GLACIER_SWING PASS four original distinct poses, actual chilled damage and unchanged cooldown")
	quit()
