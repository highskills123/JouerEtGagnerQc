extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(16,true);scene.field.set_process(false);await process_frame
	var f=scene.field
	assert(f.dragon_breath_art==null and f.missing_enemy_frames(["rimedragon"])==5)
	f.prepare_enemy_wave(["rimedragon"])
	assert(f.dragon_breath_art!=null and f.missing_enemy_frames(["rimedragon"])==0)
	var art:Texture2D=f.dragon_breath_art
	var img:Image=art.get_image();if img.is_compressed():img.decompress()
	assert(art.get_width()==768 and img.detect_alpha()!=Image.ALPHA_NONE and img.get_pixel(384,384).a<.05)
	var b=DATA.new(scene.catalog,16,"normal")
	b.wave=29;assert(b.begin_wave());b.queue.clear();b.spawn("rimedragon")
	for type in ["scout","scout","scout","armor"]:b.spawn(type)
	var dragon:Dictionary=b.enemies[0];dragon.progress=5.0
	var near:Dictionary=b.enemies[1];near.progress=5.0
	var far:Dictionary=b.enemies[2];far.progress=20.0
	var burning:Dictionary=b.enemies[3];burning.progress=5.0;burning.burn=2.0
	var near2:Dictionary=b.enemies[4];near2.progress=5.0
	var hp:float=near.hp
	dragon.hp=dragon.max_hp*.64
	b.update_rime_dragon(dragon,.02)
	assert(dragon.dragon_charge>0)
	dragon.burn=1.0;b.update_rime_dragon(dragon,.02)
	assert(b.rime_breaths_broken==1 and b.attack_fx.all(func(fx):return fx.kind!="dragon_breath"))
	dragon.burn=0;dragon.dragon_recover=0;dragon.hp=dragon.max_hp*.29
	b.update_rime_dragon(dragon,.02);assert(dragon.dragon_charge>0)
	b.update_rime_dragon(dragon,3.1)
	var fx:Dictionary=b.attack_fx[-1]
	assert(fx.kind=="dragon_breath" and fx.affected_total==2 and fx.affected_points.size()==2)
	assert(b.dragon_frosted(near) and b.dragon_frosted(near2) and not b.dragon_frosted(far) and burning.dragon_frost==0)
	assert(near.hp==hp and f.dragon_breath_texture(fx)==art)
	assert(f.dragon_breath_texture({"kind":"skill"})==null)
	print("NATIVE_RIME_BREATH_ART PASS true release and affected allies, no damage, actual interrupt and targeted prewarm")
	quit()
