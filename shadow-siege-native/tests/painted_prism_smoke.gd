extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	var art:Texture2D=scene.guardian_portrait("prism")
	assert(art.resource_path.ends_with("prism-scribe-painted.webp"))
	assert(scene.field.guardian_texture("prism")==art)
	var im:Image=art.get_image();if im.is_compressed():im.decompress()
	assert(im.get_width()==384 and im.get_height()==384 and im.detect_alpha()!=Image.ALPHA_NONE)
	var b=scene.battle
	assert(b.place(Vector2i(1,1),"prism") and b.begin_wave())
	b.queue.clear();b.hero_attack_cd=100;b.spawn("shield")
	var e:Dictionary=b.enemies[0]
	var shield_before:float=e.shield
	e.progress=1.0;e.freeze=2.0
	b.step(0.01)
	assert(e.shield<shield_before)
	print("NATIVE_PAINTED_PRISM PASS original portrait and combat art, actual shield-piercing attack")
	quit()
