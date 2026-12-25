extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	var b=scene.battle
	assert(b.begin_wave())
	b.queue.clear();b.hero_attack_cd=100;b.spawn("shield")
	var e:Dictionary=b.enemies[0]
	assert(scene.enemy_portrait("shield")==scene.field.enemy_texture("shield"))
	assert(e.shield>0 and scene.field.enemy_display_tint(e)==Color.WHITE)
	var frames:Dictionary={}
	for i in range(35):
		b.step(.05)
		var frame:int=scene.field.enemy_walk_frame(e);frames[frame]=true
		assert(scene.field.enemy_walk_texture(e).resource_path.ends_with("sentinel-walk-%d.webp" % frame))
	assert(frames.size()==4 and e.progress>0)
	b.hit(e,e.shield+1.0)
	assert(e.shield<=0 and e.hp>0)
	assert(scene.field.enemy_walk_texture(e).resource_path.ends_with("sentinel-unwarded-%d.webp" % scene.field.enemy_walk_frame(e)))
	for tex in scene.field.SENTINEL_UNWARDED_WALK:
		assert(tex.get_width()==640)
	e.flash=0.0
	assert(scene.field.enemy_display_tint(e)!=Color.WHITE)
	e.freeze=1.0
	var freeze_frame:int=scene.field.enemy_walk_frame(e);b.step(.2)
	assert(scene.field.enemy_walk_frame(e)==freeze_frame)
	for texture in scene.field.SENTINEL_WALK:
		var img:Image=texture.get_image()
		if img.is_compressed():img.decompress()
		assert(img.get_width()==640 and img.detect_alpha()!=Image.ALPHA_NONE)
	print("NATIVE_SENTINEL_WALK PASS four progress-linked poses, real shield exhaustion dims body, freeze and portrait")
	quit()
