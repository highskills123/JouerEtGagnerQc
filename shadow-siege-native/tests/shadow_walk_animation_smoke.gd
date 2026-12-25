extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	var b=scene.battle;b.begin_wave();b.queue.clear();b.hero_attack_cd=100
	b.spawn("scout");var e:Dictionary=b.enemies[0]
	var frames:Dictionary={}
	for i in range(40):
		b.step(0.025)
		frames[scene.field.enemy_walk_frame(e)]=true
	assert(frames.size()==4)
	e.freeze=1.0
	var frame:int=scene.field.enemy_walk_frame(e)
	var pos:Vector2=b.point(e)
	b.step(0.25)
	assert(scene.field.enemy_walk_frame(e)==frame and b.point(e)==pos)
	for tex in scene.field.SHADOW_WALK:
		var img:Image=tex.get_image()
		if img.is_compressed():img.decompress()
		assert(img.detect_alpha()!=Image.ALPHA_NONE and tex.get_width()==640)
	for p in [Vector2(9,0),Vector2(8,0),Vector2(8,1)]:b.alternate_path.append(p)
	e.lane=1;e.progress=0.1
	assert(scene.field.enemy_walk_facing(e)==-1.0)
	e.lane=0;e.progress=0.1
	assert(scene.field.enemy_walk_facing(e)==1.0)
	assert(scene.field.enemy_walk_texture(e)!=scene.field.enemy_texture("scout"))
	print("NATIVE_SHADOW_WALK PASS four genuine painted gait frames, freeze stops pose and lane facing")
	quit()
