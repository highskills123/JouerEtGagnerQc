extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	for i in range(4):assert(scene.campaign.record_win(i,15,15))
	scene.start(0);await process_frame
	var b=scene.battle;b.gold=2000
	assert(b.place(Vector2i(1,1),"blade"))
	b.begin_wave();b.queue.clear();b.hero_attack_cd=100
	b.spawn("binder")
	var e:Dictionary=b.enemies[0]
	var t:Dictionary=b.towers[0];t.cooldown=100
	var frames:Dictionary={}
	for i in range(60):
		b.step(0.025)
		frames[scene.field.enemy_walk_frame(e)]=true
	assert(frames.size()==4)
	for tex in scene.field.BINDER_FLOAT:
		var img:Image=tex.get_image()
		if img.is_compressed():img.decompress()
		assert(img.detect_alpha()!=Image.ALPHA_NONE and tex.get_width()==640)
	assert(scene.enemy_portrait("binder")==scene.field.enemy_texture("binder"))
	e.progress=1.0
	assert(b.binder_source(t)==e and scene.field.enemy_walk_texture(e) in scene.field.BINDER_FLOAT)
	e.freeze=1.0
	var frame:int=scene.field.enemy_walk_frame(e)
	var pos:Vector2=b.point(e)
	b.step(0.25)
	assert(b.binder_source(t).is_empty() and scene.field.enemy_walk_frame(e)==frame and b.point(e)==pos)
	e.freeze=0.0
	assert(b.binder_source(t)==e)
	e.burn=2
	assert(b.binder_source(t).is_empty())
	e.burn=0
	assert(b.binder_source(t)==e)
	assert(b.place(Vector2i(2,1),"warder") and b.binder_source(t).is_empty())
	print("NATIVE_BINDER_FLOAT PASS painted movement frames and actual Dusk Binder link severed by freeze, burn or Warder")
	quit()
