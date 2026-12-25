extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	var b=scene.battle
	assert(b.begin_wave())
	b.queue.clear();b.hero_attack_cd=100;b.spawn("armor")
	var e:Dictionary=b.enemies[0]
	assert(scene.enemy_portrait("armor")==scene.field.enemy_texture("armor"))
	var frames:Dictionary={}
	for i in range(35):
		b.step(.06)
		var frame:int=scene.field.enemy_walk_frame(e);frames[frame]=true
		assert(scene.field.enemy_walk_texture(e).resource_path.ends_with("oni-walk-%d.webp" % frame))
	assert(frames.size()==4 and e.progress>0)
	e.freeze=1.0
	var freeze_frame:int=scene.field.enemy_walk_frame(e)
	var freeze_progress:float=e.progress
	b.step(.2)
	assert(scene.field.enemy_walk_frame(e)==freeze_frame and e.progress==freeze_progress)
	for texture in scene.field.ONI_WALK:
		var img:Image=texture.get_image()
		if img.is_compressed():img.decompress()
		assert(img.get_width()==640 and img.detect_alpha()!=Image.ALPHA_NONE)
	print("NATIVE_ONI_WALK PASS four genuine progress-linked heavy armored Oni poses, freeze stops gait, actual enemy portrait")
	quit()
