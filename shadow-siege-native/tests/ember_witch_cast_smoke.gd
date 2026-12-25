extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	var b=scene.battle
	assert(b.place(Vector2i(1,1),"flame") and b.begin_wave())
	b.queue.clear();b.hero_attack_cd=100;b.spawn("scout")
	var e:Dictionary=b.enemies[0];e.hp=1000;e.progress=1.0;e.freeze=5.0
	var t:Dictionary=b.towers[0]
	b.step(0.01)
	assert(b.archer_frame(t.id)==0 and e.hp==1000 and e.burn==0)
	assert(scene.field.guardian_attack_texture(t).resource_path.ends_with("ember-cast-0.webp"))
	b.step(0.10);assert(b.archer_frame(t.id)==1 and b.arrows.is_empty())
	assert(scene.field.guardian_attack_texture(t).resource_path.ends_with("ember-cast-1.webp"))
	b.step(0.10);assert(b.archer_frame(t.id)==2 and b.arrows.size()==1 and e.burn==0)
	assert(scene.field.guardian_attack_texture(t).resource_path.ends_with("ember-cast-2.webp"))
	b.step(0.07);assert(b.archer_frame(t.id)==3 and e.hp==1000)
	assert(scene.field.guardian_attack_texture(t).resource_path.ends_with("ember-cast-3.webp"))
	b.step(0.08);assert(e.hp<1000 and e.burn>0 and b.arrows.is_empty())
	assert(b.attack_fx.any(func(f):return f.kind=="ember_impact"))
	for tex in scene.field.EMBER_CAST:
		var img:Image=tex.get_image()
		if img.is_compressed():img.decompress()
		assert(img.detect_alpha()!=Image.ALPHA_NONE and tex.get_width()==768)
	print("NATIVE_EMBER_CAST PASS genuine four poses and actual damage and burn only on ember bolt impact")
	quit()
