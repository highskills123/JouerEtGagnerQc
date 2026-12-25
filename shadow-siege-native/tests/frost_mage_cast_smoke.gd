extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	var b=scene.battle
	assert(b.place(Vector2i(1,1),"frost") and b.begin_wave())
	b.queue.clear();b.hero_attack_cd=100;b.spawn("scout")
	var e:Dictionary=b.enemies[0];e.hp=1000;e.progress=1.0;e.freeze=5.0
	var t:Dictionary=b.towers[0]
	b.step(0.01)
	assert(b.archer_frame(t.id)==0 and e.hp==1000 and e.slow==0)
	assert(scene.field.guardian_attack_texture(t).resource_path.ends_with("frost-cast-0.webp"))
	b.step(0.10);assert(b.archer_frame(t.id)==1 and b.arrows.is_empty())
	b.step(0.10);assert(b.archer_frame(t.id)==2 and b.arrows.size()==1 and e.slow==0)
	b.step(0.07);assert(b.archer_frame(t.id)==3 and e.hp==1000)
	b.step(0.08);assert(e.hp<1000 and e.slow>0 and b.arrows.is_empty())
	assert(b.attack_fx.any(func(f):return f.kind=="frost_impact"))
	for tex in scene.field.FROST_CAST:
		var img:Image=tex.get_image()
		if img.is_compressed():img.decompress()
		assert(img.detect_alpha()!=Image.ALPHA_NONE and tex.get_width()==768)
	var bolt:Texture2D=scene.field.FROST_BOLT_ART
	var pixels:=bolt.get_image()
	if pixels.is_compressed():pixels.decompress()
	assert(bolt.get_width()==768 and bolt.get_height()==256 and pixels.detect_alpha()!=Image.ALPHA_NONE)
	print("NATIVE_FROST_CAST PASS genuine four poses and actual damage/slow only on frost bolt impact")
	quit()
