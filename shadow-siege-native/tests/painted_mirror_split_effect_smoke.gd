extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(9,true);await process_frame;scene.field.set_process(false)
	var b=scene.battle;var f=scene.field
	var art:Texture2D=f.load_mirror_split_art()
	var image:=art.get_image()
	if image.is_compressed():image.decompress()
	assert(art.get_size()==Vector2(768,768) and image.detect_alpha()!=Image.ALPHA_NONE and image.get_pixel(0,0).a<.02)
	assert(f.mirror_split_extent(50,1)<f.mirror_split_extent(50,.2))
	assert(scene.combat_audio.KINDS.mirror_split=="shield")
	assert(b.begin_wave())
	for i in range(1600):
		b.step(.025)
		if b.enemies.any(func(e):return e.type=="husk"):break
	var husk:Dictionary={}
	for e in b.enemies:
		if e.type=="husk":husk=e;break
	assert(not husk.is_empty() and not husk.charred)
	b.hit(husk,husk.max_hp*2,1.0,true);b.step(.01)
	assert(b.enemies.filter(func(e):return e.type=="splinter").size()==2)
	var split:Array=b.attack_fx.filter(func(fx):return fx.kind=="mirror_split")
	assert(split.size()==1 and is_equal_approx(float(split[0].duration),.45))
	var at:Vector2=split[0].target
	assert(at.distance_to(b.point(husk))<.05)
	b.spawn("husk");var burned:Dictionary=b.enemies.back();burned.charred=true
	b.hit(burned,burned.max_hp*2,1.0,true);b.step(.01)
	assert(b.attack_fx.filter(func(fx):return fx.kind=="mirror_split").size()==1 and b.enemies.filter(func(e):return e.type=="splinter").size()==2)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_PAINTED_MIRROR_SPLIT PASS original transparent expanding effect only on genuine two-fragment spawn, burn counter suppresses effect")
	quit()
