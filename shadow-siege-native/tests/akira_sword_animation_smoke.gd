extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	var b=scene.battle;assert(b.hero_id=="akira" and b.begin_wave())
	b.queue.clear();b.spawn("scout")
	var e:Dictionary=b.enemies[0];e.hp=1000;e.max_hp=1000;e.progress=3.0
	b.hero_cell=b.point(e);e.freeze=5.0
	b.step(0.02)
	assert(b.swing_frame()==0 and e.hp==1000)
	var first:Texture2D=scene.field.hero_attack_texture()
	assert(first.resource_path.ends_with("akira-swing-0.webp"))
	b.step(0.13);assert(b.swing_frame()==1 and e.hp==1000)
	assert(scene.field.hero_attack_texture()!=first)
	b.step(0.03);assert(e.hp<1000 and b.attack_fx.any(func(f):return f.kind=="sword_impact"))
	b.step(0.10);assert(b.swing_frame()==2)
	b.step(0.12);assert(b.swing_frame()==3)
	b.step(0.12);assert(b.swing_frame()==-1 and scene.field.hero_attack_texture()==scene.field.hero_texture())
	for t in scene.field.AKIRA_SWING:
		var img:Image=t.get_image()
		if img.is_compressed():img.decompress()
		assert(t.get_width()==768 and t.get_height()==768 and img.detect_alpha()!=Image.ALPHA_NONE)
	print("NATIVE_AKIRA_SWORD PASS four separate hand-painted attack poses, target-timed hit, follow-through and idle")
	quit()
