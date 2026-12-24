extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.campaign.unlocked=17;scene.start(16);await process_frame
	var b=scene.battle
	var art:Texture2D=scene.field.enemy_texture("rimedragon")
	var img:Image=art.get_image()
	if img.is_compressed():img.decompress()
	assert(art.get_width()==448 and art.get_height()==448 and img.detect_alpha()!=Image.ALPHA_NONE and scene.enemy_portrait("rimedragon")==art)
	assert(scene.field.enemy_texture("monarch")!=art)
	var wave:int=-1
	for i in range(b.map.waveQueues.size()):
		if "rimedragon" in b.map.waveQueues[i]:wave=i;break
	assert(wave>=0);b.wave=wave
	assert(b.next_wave_intel().any(func(r):return r.type=="rimedragon"))
	assert(b.begin_wave());b.hero_attack_cd=1000
	var e:Dictionary={}
	for i in range(4500):
		b.step(0.05);b.lives=b.max_lives
		for foe in b.enemies:
			if foe.type=="rimedragon":e=foe;break
		if not e.is_empty():break
	assert(not e.is_empty())
	b.step(0.1)
	var logic:Vector2=b.point(e);var offset:Vector2=scene.field.enemy_visual_offset(e)
	e.freeze=1.0;b.step(0.1)
	assert(b.point(e)==logic and scene.field.enemy_visual_offset(e)==offset)
	print("NATIVE_PAINTED_RIME_DRAGON PASS original transparent 448px boss, shared scout portrait, live Emberglass campaign spawn and freeze visual")
	quit()
