extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(12,true);await process_frame
	var b=scene.battle
	var art:Texture2D=scene.field.enemy_texture("matriarch")
	var img:Image=art.get_image()
	if img.is_compressed():img.decompress()
	assert(art.get_width()==448 and art.get_height()==448 and img.detect_alpha()!=Image.ALPHA_NONE and scene.enemy_portrait("matriarch")==art)
	assert(scene.field.enemy_texture("scout")!=art)
	assert(b.next_wave_intel().any(func(r):return r.type=="matriarch" and "2.4" in r.tip))
	assert(b.begin_wave());b.hero_attack_cd=100
	var e:Dictionary={}
	for i in range(1000):
		b.step(0.05)
		for foe in b.enemies:
			if foe.type=="matriarch":e=foe;break
		if not e.is_empty():break
	assert(not e.is_empty())
	b.step(0.1)
	var logic:Vector2=b.point(e);var offset:Vector2=scene.field.enemy_visual_offset(e)
	e.freeze=1.0;b.step(0.1)
	assert(b.point(e)==logic and scene.field.enemy_visual_offset(e)==offset)
	print("NATIVE_PAINTED_MATRIARCH PASS real boss spawn, scout/field share painted alpha, motion freeze and no hitbox changes")
	quit()
