extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(29,true);scene.field.set_process(false);await process_frame
	var f=scene.field
	assert(not f.enemy_pose_cache.has("sphinx_charge") and f.missing_enemy_frames(["sphinx"])==4)
	f.prepare_enemy_wave(["sphinx"])
	assert(f.enemy_pose_cache.sphinx_charge.size()==4 and f.missing_enemy_frames(["sphinx"])==0)
	var distinct:Dictionary={}
	for art in f.enemy_pose_cache.sphinx_charge:
		var img:Image=art.get_image()
		if img.is_compressed():img.decompress()
		assert(art.get_width()==768 and img.detect_alpha()!=Image.ALPHA_NONE and img.get_pixel(0,0).a<.01)
		distinct[art.resource_path]=true
	assert(distinct.size()==4)
	var b=DATA.new(scene.catalog,23,"normal","ren")
	b.wave=29;assert(b.begin_wave());b.queue.clear();b.spawn("sphinx");b.hero_attack_cd=100
	var e:Dictionary=b.enemies[0];e.progress=5.0
	assert(f.sphinx_charge_texture(e)==f.PAINTED_SPHINX)
	e.hp=e.max_hp*.67;b.step(.02)
	assert(e.sphinx_charge>0 and f.sphinx_charge_pose(e)==0)
	var seen:Dictionary={}
	for i in range(140):
		var pose:int=f.sphinx_charge_pose(e)
		if pose>=0:
			seen[pose]=true;assert(f.sphinx_charge_texture(e)==f.enemy_pose_cache.sphinx_charge[pose])
		b.step(.02)
	assert(seen.size()==4 and e.sphinx_charge==0 and b.sphinx_wards_raised==1 and f.sphinx_charge_texture(e)==f.PAINTED_SPHINX)
	e.hp=e.max_hp*.31
	for i in range(70):b.step(.02)
	assert(e.sphinx_charge>0)
	e.etcher_time=1.0;b.step(.02)
	assert(e.sphinx_charge==0 and b.sphinx_rituals_broken==1 and f.sphinx_charge_texture(e)==f.PAINTED_SPHINX)
	print("NATIVE_SPHINX_CHARGE_ART PASS real four riddle poses, actual ward and mark interruption")
	quit()
