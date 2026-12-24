extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	assert(scene.campaign.record_win(0,15,15) and scene.campaign.equip_skin("hero","ember"))
	scene.start(0);await process_frame
	var b=scene.battle;assert(b.hero_id=="akira" and b.hero_skin_id=="ember" and b.begin_wave())
	b.queue.clear();b.spawn("scout")
	var e:Dictionary=b.enemies[0];e.hp=1000;e.max_hp=1000;e.progress=3.0
	b.hero_cell=b.point(e);e.freeze=5.0
	b.step(0.02)
	assert(b.swing_frame()==0 and e.hp==1000)
	var first:Texture2D=scene.field.hero_attack_texture()
	assert(first.resource_path.ends_with("akira-ember-swing-0.webp"))
	b.step(0.13);assert(b.swing_frame()==1 and e.hp==1000)
	assert(scene.field.hero_attack_texture().resource_path.ends_with("akira-ember-swing-1.webp"))
	b.step(0.03);assert(e.hp<1000 and b.attack_fx.any(func(f):return f.kind=="sword_impact"))
	b.step(0.10);assert(b.swing_frame()==2 and scene.field.hero_attack_texture().resource_path.ends_with("akira-ember-swing-2.webp"))
	b.step(0.12);assert(b.swing_frame()==3 and scene.field.hero_attack_texture().resource_path.ends_with("akira-ember-swing-3.webp"))
	b.step(0.12);assert(b.swing_frame()==-1 and scene.field.hero_attack_texture()==scene.field.hero_texture() and scene.field.hero_texture().get_width()==768)
	for t in scene.field.AKIRA_EMBER_SWING:
		var img:Image=t.get_image()
		if img.is_compressed():img.decompress()
		assert(t.get_width()==384 and t.get_height()==384 and img.detect_alpha()!=Image.ALPHA_NONE)
	print("NATIVE_EMBER_SWORD PASS four separate hand-painted attack poses, target-timed hit, follow-through and idle")
	quit()
