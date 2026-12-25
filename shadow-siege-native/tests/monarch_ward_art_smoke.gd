extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(15,true);scene.field.set_process(false);await process_frame
	var f=scene.field
	assert(f.monarch_ward_art==null)
	assert(f.missing_enemy_frames(["monarch"])==5)
	f.prepare_enemy_wave(["monarch"])
	assert(f.monarch_ward_art!=null and f.missing_enemy_frames(["monarch"])==0)
	var art:Texture2D=f.monarch_ward_art
	var image:=art.get_image()
	if image.is_compressed():image.decompress()
	assert(art.get_width()==768 and image.detect_alpha()!=Image.ALPHA_NONE)
	assert(image.get_pixel(384,384).a<0.05 and image.get_used_rect().size.x>500)
	var b=DATA.new(scene.catalog,15,"normal")
	b.wave=27;assert(b.begin_wave());b.queue.clear();b.spawn("monarch");b.hero_attack_cd=100
	var e:Dictionary=b.enemies[0];e.progress=5.0
	assert(f.monarch_ward_texture(e)==null)
	e.hp=e.max_hp*.64;b.step(.02)
	assert(f.monarch_ward_texture(e)==art and e.shield>0 and e.crystal_charge>0)
	b.tower_hit({"id":1,"type":"prism"},e,e.shield);b.step(.02)
	assert(f.monarch_ward_texture(e)==null and b.crystal_wards_broken==1)
	e.hp=e.max_hp*.29
	for i in range(70):b.step(.02)
	assert(f.monarch_ward_texture(e)==art)
	for i in range(180):b.step(.02)
	assert(f.monarch_ward_texture(e)==null and b.enemies.filter(func(foe):return foe.type=="lattice").size()==2)
	print("NATIVE_MONARCH_WARD_ART PASS transparent painted ward, actual charge, interruption and release, prewarm count")
	quit()
