extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	var b=scene.battle;b.begin_wave();b.queue.clear();b.hero_attack_cd=100
	b.spawn("healer");var e:Dictionary=b.enemies[0]
	var frames:Dictionary={}
	for i in range(70):
		b.step(0.025)
		frames[scene.field.enemy_walk_frame(e)]=true
	assert(frames.size()==4)
	e.freeze=1.0
	var frame:int=scene.field.enemy_walk_frame(e)
	var pos:Vector2=b.point(e)
	b.step(0.25)
	assert(scene.field.enemy_walk_frame(e)==frame and b.point(e)==pos)
	for tex in scene.field.SHAMAN_WALK:
		var img:Image=tex.get_image()
		if img.is_compressed():img.decompress()
		assert(img.detect_alpha()!=Image.ALPHA_NONE and tex.get_width()==640)
	assert(scene.enemy_portrait("healer")==scene.field.enemy_texture("healer"))
	b.spawn("armor")
	var ally:Dictionary=b.enemies.back();ally.progress=e.progress;ally.hp=10
	e.heal_cd=0.0;b.update_shaman(e,0.05)
	assert(ally.hp>10)
	var effects:Array[Dictionary]=b.attack_fx.filter(func(f):return f.kind=="heal")
	assert(not effects.is_empty())
	var art:Texture2D=scene.field.heal_art_texture(effects[-1])
	assert(art and art.get_width()==768 and scene.field.heal_art_texture({"kind":"shot","radius":1.45})==null)
	var pixels:=art.get_image()
	if pixels.is_compressed():pixels.decompress()
	assert(pixels.detect_alpha()!=Image.ALPHA_NONE)
	print("NATIVE_SHAMAN_WALK PASS four painted gait frames, freeze, codex and genuine healing")
	quit()
