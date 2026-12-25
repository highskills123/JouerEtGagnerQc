extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.chosen_hero="hana";scene.start(0);await process_frame
	var b=scene.battle
	var f=scene.field
	assert(b.place(Vector2i(1,1),"blade"))
	assert(b.begin_wave());b.queue.clear()
	assert(not b.cast(Vector2i(0,0)) and b.attack_fx.is_empty())
	b.spawn("scout");var e:Dictionary=b.enemies[0];e.hp=1000;e.max_hp=1000
	b.towers[0].cooldown=1.6
	assert(b.cast(Vector2i(b.point(e).round())) and e.hp<1000 and is_equal_approx(b.towers[0].cooldown,0.8))
	var art:Texture2D=f.spell_art_texture(b.attack_fx[-1])
	assert(art==f.HANA_LOTUS_VFX and art.get_width()==768)
	var img:Image=art.get_image()
	if img.is_compressed():img.decompress()
	assert(img.detect_alpha()!=Image.ALPHA_NONE and img.get_pixel(384,384).a<0.10)
	assert(f.spell_art_texture({"kind":"skill"})==null)
	b.tick_fx(1.0);assert(b.attack_fx.is_empty())
	print("NATIVE_PAINTED_HANA_SPELL PASS actual Lotus Pulse damage and tower cooldown reduction, painted transparent lotus VFX")
	quit()
