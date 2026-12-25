extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(16,true);scene.field.set_process(false);await process_frame
	var f=scene.field
	assert(not f.enemy_pose_cache.has("dragon_charge") and f.missing_enemy_frames(["rimedragon"])==5)
	f.prepare_enemy_wave(["rimedragon"])
	assert(f.enemy_pose_cache.dragon_charge.size()==4 and f.missing_enemy_frames(["rimedragon"])==0)
	var distinct:Dictionary={}
	for art in f.enemy_pose_cache.dragon_charge:
		var img:Image=art.get_image()
		if img.is_compressed():img.decompress()
		assert(art.get_width()==768 and img.detect_alpha()!=Image.ALPHA_NONE)
		distinct[art.resource_path]=true
	assert(distinct.size()==4)
	var b=DATA.new(scene.catalog,16,"normal","akira")
	b.wave=29;assert(b.begin_wave());b.queue.clear();b.spawn("rimedragon");b.spawn("scout");b.hero_attack_cd=100
	var dragon:Dictionary=b.enemies[0];dragon.progress=5.0
	var ally:Dictionary=b.enemies[1];ally.progress=5.0
	assert(f.dragon_charge_texture(dragon)==f.PAINTED_RIME_DRAGON)
	dragon.hp=dragon.max_hp*.64;b.step(.02)
	assert(dragon.dragon_charge>0 and f.dragon_charge_pose(dragon)==0)
	var seen:Dictionary={}
	for i in range(160):
		var pose:int=f.dragon_charge_pose(dragon)
		if pose>=0:
			seen[pose]=true
			assert(f.dragon_charge_texture(dragon)==f.enemy_pose_cache.dragon_charge[pose])
		b.step(.02)
	assert(seen.size()==4 and dragon.dragon_charge==0 and f.dragon_charge_texture(dragon)==f.PAINTED_RIME_DRAGON)
	# Keep the ally beside the dragon for a second actual release or
	# fire interruption; the existing mechanics, not art, decide outcomes.
	dragon.hp=dragon.max_hp*.29
	for i in range(70):b.step(.02)
	assert(dragon.dragon_charge>0)
	dragon.burn=1.0;b.step(.02)
	assert(dragon.dragon_charge==0 and b.rime_breaths_broken==1 and f.dragon_charge_texture(dragon)==f.PAINTED_RIME_DRAGON)
	print("NATIVE_RIME_CHARGE_ART PASS four actual breath poses, prewarm, release and fire interruption")
	quit()
