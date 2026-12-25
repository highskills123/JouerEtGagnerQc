extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame;scene.field.set_process(false)
	var b=scene.battle;var f=scene.field
	assert(b.place(Vector2i(2,3),"spirit") and b.begin_wave())
	b.spawn("riftduelist")
	var e:Dictionary=b.enemies[-1];e.progress=2.0
	assert(b.rift_coverage(e)==1 and b.rift_veiled(e))
	var hp:float=e.hp;b.guardian_hit(e,100.0)
	assert(is_equal_approx(hp-e.hp,65.0))
	assert(b.place(Vector2i(1,3),"blade"))
	assert(b.rift_coverage(e)==2 and not b.rift_veiled(e))
	hp=e.hp;b.guardian_hit(e,100.0);assert(is_equal_approx(hp-e.hp,100.0))
	# The hero's actual hit path bypasses lone-guardian resistance.
	b.towers[-1].time_lock=2.0
	assert(b.rift_coverage(e)==1 and b.rift_veiled(e))
	hp=e.hp;b.hit(e,10.0);assert(is_equal_approx(hp-e.hp,10.0))
	var hashes:Dictionary={}
	for pose in range(4):
		e.progress=2.0+pose*.125+.01
		assert(f.enemy_walk_frame(e)==pose)
		var tex:Texture2D=f.enemy_walk_texture(e);var im:Image=tex.get_image()
		if im.is_compressed():im.decompress()
		assert(tex.get_size()==Vector2(768,768) and im.detect_alpha()!=Image.ALPHA_NONE)
		hashes[hash(im.get_data())]=true
	assert(hashes.size()==4 and scene.enemy_portrait("riftduelist")==f.RIFT_DUELIST_IDLE)
	b.configure_survival();assert("riftduelist" in b.wave_queue(62) and "riftduelist" not in b.wave_queue(58))
	assert("two damaging guardians" in b.enemy_tip("riftduelist",b.data.enemies.riftduelist))
	print("NATIVE_RIFT_DUELIST PASS genuine 35% lone-guardian veil, overlapping actual towers, hero damage, four original gait frames and Survival 62")
	quit()
