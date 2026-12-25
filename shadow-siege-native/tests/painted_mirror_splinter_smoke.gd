extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false)
	var portrait:Texture2D=scene.enemy_portrait("splinter")
	assert(portrait.get_size()==Vector2(640,640) and portrait!=scene.enemy_portrait("husk"))
	var image:=portrait.get_image()
	if image.is_compressed():image.decompress()
	assert(image.detect_alpha()!=Image.ALPHA_NONE and image.get_pixel(0,0).a<.02 and image.get_used_rect().has_area())
	scene.start(9,true);await process_frame;scene.field.set_process(false)
	var b=scene.battle;var f=scene.field
	assert(f.enemy_texture("splinter")==portrait and "splinter" in f.SHADOWED_ENEMIES)
	assert(b.begin_wave())
	for i in range(1600):
		b.step(.025)
		if b.enemies.any(func(e):return e.type=="husk"):break
	var husk:Dictionary={}
	for e in b.enemies:
		if e.type=="husk":husk=e;break
	assert(not husk.is_empty() and not husk.charred)
	b.hit(husk,husk.max_hp*2,1.0,true);b.step(.01)
	var shards:Array=b.enemies.filter(func(e):return e.type=="splinter")
	assert(shards.size()==2)
	var e:Dictionary=shards[0]
	var old:=float(e.progress);var off:Vector2=f.enemy_visual_offset(e)
	b.step(.1)
	assert(e.progress>old and not f.enemy_visual_offset(e).is_equal_approx(off))
	assert(absf(f.enemy_walk_facing(e))==1.0 and f.enemy_texture(e.type)==portrait)
	scene.combat_audio.stop_all();scene.queue_free();await process_frame;await create_timer(.35).timeout
	print("NATIVE_PAINTED_MIRROR_SPLINTER PASS both real spawned fragments use new transparent 640px art, actual movement-linked hover and route facing")
	quit()
