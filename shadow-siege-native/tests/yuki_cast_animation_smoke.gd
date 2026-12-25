extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.chosen_hero="yuki";scene.start(0);await process_frame
	var b=scene.battle
	assert(b.hero_id=="yuki" and b.begin_wave())
	b.queue.clear();b.spawn("scout")
	var e:Dictionary=b.enemies[0];e.hp=1000;e.max_hp=1000;e.progress=3.0;e.freeze=5.0
	b.hero_cell=b.point(e)+Vector2(-1,0)
	b.step(0.02)
	assert(b.swing_frame()==0 and e.hp==1000)
	assert(scene.field.hero_attack_texture().resource_path.ends_with("yuki-cast-0.webp"))
	b.step(0.13);assert(b.swing_frame()==1 and b.ice_shards.is_empty())
	b.step(0.13);assert(b.swing_frame()==2 and b.ice_shards.size()==1 and e.hp==1000)
	b.step(0.11);assert(b.swing_frame()==3 and b.ice_shards.size()==1)
	b.step(0.12);assert(e.hp<1000 and b.ice_shards.is_empty() and b.swing_frame()==-1)
	assert(b.attack_fx.any(func(f):return f.kind=="ice_impact"))
	for t in scene.field.YUKI_CAST:
		var img:Image=t.get_image()
		if img.is_compressed():img.decompress()
		assert(t.get_width()==768 and t.get_height()==768 and img.detect_alpha()!=Image.ALPHA_NONE)
	var bolt:Texture2D=scene.field.FROST_BOLT_ART
	var pixels:=bolt.get_image()
	if pixels.is_compressed():pixels.decompress()
	assert(bolt.get_width()==768 and bolt.get_height()==256 and pixels.detect_alpha()!=Image.ALPHA_NONE)
	print("NATIVE_YUKI_CAST PASS four painted cast poses, real moving crystal and damage on arrival")
	quit()
