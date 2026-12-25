extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	var b=scene.battle;assert(b.place(Vector2i(1,1),"blade") and b.begin_wave())
	b.queue.clear();b.hero_attack_cd=100;b.spawn("scout")
	var e:Dictionary=b.enemies[0];e.progress=1.0;e.hp=1000;e.max_hp=1000;e.freeze=5.0
	var t:Dictionary=b.towers[0]
	b.step(0.01);assert(b.blade_frame(t.id)==0 and e.hp==1000)
	assert(scene.field.guardian_attack_texture(t).resource_path.ends_with("blade-swing-0.webp"))
	b.step(0.10);assert(b.blade_frame(t.id)==1 and e.hp==1000)
	b.step(0.05);assert(e.hp<1000 and b.attack_fx.any(func(f):return f.kind=="sword_impact"))
	b.step(0.08);assert(b.blade_frame(t.id)==2)
	b.step(0.08);assert(b.blade_frame(t.id)==3)
	b.step(0.08);assert(b.blade_frame(t.id)==-1)
	for tex in scene.field.BLADE_SWING:
		var img:Image=tex.get_image()
		if img.is_compressed():img.decompress()
		assert(img.detect_alpha()!=Image.ALPHA_NONE and tex.get_width()==768)
	b.step(0.25);assert(b.blade_frame(t.id)==0)
	var hp:float=e.hp
	assert(b.sell(t.cell))
	b.step(0.2);assert(e.hp==hp and b.blade_strikes.is_empty())
	var art:Texture2D=scene.field.SWORD_SLASH_ART
	var pixels:=art.get_image()
	if pixels.is_compressed():pixels.decompress()
	assert(art.get_width()==768 and art.get_height()==768 and pixels.detect_alpha()!=Image.ALPHA_NONE)
	print("NATIVE_BLADE_STRIKE PASS four painted sword frames, timed real hit and sold-tower cancellation")
	quit()
