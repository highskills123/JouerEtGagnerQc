extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	for i in range(4):assert(scene.campaign.record_win(i,15,15))
	scene.start(0);await process_frame;scene.set_process(false)
	var b=scene.battle;var f=scene.field
	assert(b.place(Vector2i(1,1),"glacier"))
	var t:Dictionary=b.towers[0]
	assert(b.begin_wave());b.queue.clear();b.hero_attack_cd=100
	b.spawn("scout")
	var e:Dictionary=b.enemies[0];e.hp=1000;e.progress=1.0;e.freeze=5.0
	b.step(.01)
	var fx:Dictionary=b.glacier_pulse(t)
	assert(fx.kind=="glacier_strike" and e.hp==958 and fx.target==b.point(e))
	var art:Texture2D=f.glacier_slash_texture(fx)
	assert(art.get_size()==Vector2(768,768) and f.glacier_slash_texture({"kind":"shot"})==null)
	var img:Image=art.get_image()
	if img.is_compressed():img.decompress()
	assert(img.detect_alpha()!=Image.ALPHA_NONE and img.get_used_rect().size.y>500)
	var a:Vector2=f.center(fx.origin);var z:Vector2=f.center(fx.target)
	var g:Dictionary=f.glacier_slash_geometry(a,z,64,1.0)
	assert(g.impact==z and is_equal_approx(g.angle,(z-a).angle()+PI*.75))
	assert(g.anchor.distance_to(z)<g.extent*.21)
	var later:Dictionary=f.glacier_slash_geometry(a,z,64,.5)
	assert(later.extent>g.extent)
	b.tick_fx(.40);assert(b.glacier_pulse(t).is_empty())
	assert(e.hp==958)
	print("NATIVE_GLACIER_SLASH_ART PASS original cold crescent at actual hit, directional geometry, real damage and expiry")
	quit()
