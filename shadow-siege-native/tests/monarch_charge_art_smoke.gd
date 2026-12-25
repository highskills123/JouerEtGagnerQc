extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(15,true);scene.field.set_process(false);await process_frame
	var f=scene.field
	assert(not f.enemy_pose_cache.has("monarch_charge"))
	assert(f.missing_enemy_frames(["monarch"])==4)
	assert(f.needed_enemy_families(["scout","monarch","monarch"]).has("monarch_charge"))
	f.prepare_enemy_wave(["monarch"])
	assert(f.missing_enemy_frames(["monarch"])==0 and f.enemy_pose_cache.monarch_charge.size()==4)
	var textures:Dictionary={}
	for i in range(4):
		var art:Texture2D=f.enemy_pose_cache.monarch_charge[i]
		var image:=art.get_image();if image.is_compressed():image.decompress()
		assert(art.get_width()==768 and art.get_height()==768 and image.detect_alpha()!=Image.ALPHA_NONE)
		textures[art.resource_path]=true
	assert(textures.size()==4)
	var b=DATA.new(scene.catalog,15,"normal","yuki")
	b.wave=27;assert(b.begin_wave());b.queue.clear();b.spawn("monarch");b.hero_attack_cd=100
	var e:Dictionary=b.enemies[0];e.progress=5.0
	assert(f.monarch_charge_texture(e)==f.PAINTED_MONARCH)
	e.hp=e.max_hp*.64
	b.step(.02)
	assert(f.monarch_charge_pose(e)==0)
	var poses:Dictionary={}
	for i in range(180):
		var pose:int=f.monarch_charge_pose(e)
		if pose>=0:
			poses[pose]=true
			assert(f.monarch_charge_texture(e)==f.enemy_pose_cache.monarch_charge[pose])
		b.step(.02)
	assert(poses.size()==4 and e.crystal_charge==0.0 and f.monarch_charge_texture(e)==f.PAINTED_MONARCH)
	assert(b.enemies.filter(func(foe):return foe.type=="lattice").size()==2)
	e.hp=e.max_hp*.29
	for i in range(70):b.step(.02)
	assert(e.crystal_charge>0)
	b.tower_hit({"id":1,"type":"prism"},e,e.shield)
	b.step(.02)
	assert(e.crystal_charge==0 and f.monarch_charge_texture(e)==f.PAINTED_MONARCH and b.crystal_wards_broken==1)
	print("NATIVE_MONARCH_CHARGE_ART PASS four actual charge poses, lazy prewarm, ward release and interruption")
	quit()
