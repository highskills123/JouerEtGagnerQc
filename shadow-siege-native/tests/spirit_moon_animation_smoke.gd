extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	assert(scene.campaign.record_win(0,15,15) and scene.campaign.record_win(1,15,15))
	assert(scene.campaign.equip_skin("guardian","moon"))
	scene.start(0);await process_frame
	var b=scene.battle;var f=scene.field;b.gold=1000
	assert(b.guardian_skin_id=="moon")
	assert(f.guardian_texture("spirit")==scene.guardian_portrait("spirit","moon") and f.guardian_texture("spirit")!=scene.guardian_portrait("spirit"))
	assert(b.place(Vector2i(1,1),"spirit") and b.begin_wave());b.queue.clear();b.hero_attack_cd=100;b.spawn("scout")
	var e:Dictionary=b.enemies[0];e.hp=1000;e.max_hp=1000;e.freeze=3
	var t:Dictionary=b.towers[0]
	for i in range(4):
		var step:float=[0.01,0.14,0.12,0.11][i]
		b.step(step)
		assert(b.archer_frame(t.id)==i)
		assert(f.guardian_attack_texture(t).resource_path.ends_with("spirit-moon-draw-"+str(i)+".webp"))
		if i<2:assert(b.arrows.is_empty())
		else:assert(b.arrows.size()==1 and e.hp==1000)
	b.step(.16);assert(e.hp<1000 and b.arrows.is_empty())
	assert(f.guardian_attack_texture(t)==f.PAINTED_SPIRIT_MOON and not f.guardian_pose_cache.has("spirit"))
	var hashes:Dictionary={}
	for tex in f.SPIRIT_MOON_DRAW:
		var img:Image=tex.get_image()
		if img.is_compressed():img.decompress()
		assert(tex.get_width()==768 and img.detect_alpha()!=Image.ALPHA_NONE)
		hashes[hash(img.get_data())]=true
	assert(hashes.size()==4)
	print("NATIVE_SPIRIT_MOON PASS original distinct Moonlight outfit and four genuine bow frames, projectile hits only on arrival, portrait matches")
	quit()
