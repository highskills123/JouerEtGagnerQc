extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(15,true);await process_frame
	var b=scene.battle
	var art:Texture2D=scene.field.enemy_texture("monarch")
	var img:Image=art.get_image()
	if img.is_compressed():img.decompress()
	assert(art.get_width()==448 and art.get_height()==448 and img.detect_alpha()!=Image.ALPHA_NONE and scene.enemy_portrait("monarch")==art)
	assert(scene.field.enemy_texture("archivist")!=art)
	assert(b.next_wave_intel().any(func(r):return r.type=="monarch"))
	assert(b.begin_wave());b.hero_attack_cd=100
	var e:Dictionary={}
	for i in range(1000):
		b.step(0.05)
		for foe in b.enemies:
			if foe.type=="monarch":e=foe;break
		if not e.is_empty():break
	assert(not e.is_empty())
	b.step(0.1)
	var logic:Vector2=b.point(e);var offset:Vector2=scene.field.enemy_visual_offset(e)
	e.freeze=1.0;b.step(0.1)
	assert(b.point(e)==logic and scene.field.enemy_visual_offset(e)==offset)
	var s=load("res://scripts/battle.gd").new(scene.catalog,0);s.configure_survival()
	s.wave=58;assert(s.begin_wave() and s.queue[-1]=="monarch")
	s.hero_attack_cd=1000
	for i in range(4500):
		s.step(0.05);s.lives=s.max_lives
		if s.enemies.any(func(a):return a.type=="monarch"):break
	assert(s.enemies.any(func(a):return a.type=="monarch"))
	print("NATIVE_PAINTED_MONARCH PASS live painted trial and actual ninth tactical Survival boss")
	quit()
