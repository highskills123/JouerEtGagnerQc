extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	var b=scene.battle;b.gold=1000
	assert(b.place(Vector2i(1,1),"spirit") and b.begin_wave());b.queue.clear();b.hero_attack_cd=100;b.spawn("scout")
	var e:Dictionary=b.enemies[0];e.hp=1000;e.max_hp=1000;e.freeze=3
	var tower:Dictionary=b.towers[0]
	b.step(0.01)
	assert(b.archer_frame(tower.id)==0 and b.arrows.is_empty())
	assert(scene.field.guardian_attack_texture(tower).resource_path.ends_with("spirit-draw-0.webp"))
	b.step(0.14);assert(b.archer_frame(tower.id)==1 and b.arrows.is_empty() and e.hp==1000)
	b.step(0.12);assert(b.archer_frame(tower.id)==2 and b.arrows.size()==1 and e.hp==1000)
	b.step(0.11);assert(b.archer_frame(tower.id)==3 and b.arrows.size()==1)
	b.step(0.16);assert(b.archer_frame(tower.id)==-1 and b.arrows.is_empty() and e.hp<1000)
	assert(scene.field.guardian_attack_texture(tower)==scene.field.guardian_texture("spirit"))
	for t in scene.field.SPIRIT_DRAW:
		var img:Image=t.get_image()
		if img.is_compressed():img.decompress()
		assert(t.get_width()==768 and t.get_height()==768 and img.detect_alpha()!=Image.ALPHA_NONE)
	var art:Texture2D=scene.field.ARROW_PROJECTILE_ART
	var pixels:=art.get_image()
	if pixels.is_compressed():pixels.decompress()
	assert(art.get_width()==768 and art.get_height()==256 and pixels.detect_alpha()!=Image.ALPHA_NONE)
	print("NATIVE_SPIRIT_ARCHER_DRAW PASS four genuine bow poses, release spawns arrow and hit only on arrival")
	quit()
