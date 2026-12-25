extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	for i in range(4):assert(scene.campaign.record_win(i,15,15))
	scene.start(0);await process_frame;scene.set_process(false)
	var b=scene.battle
	var f=scene.field
	assert(b.place(Vector2i(1,1),"etcher"))
	var t:Dictionary=b.towers[0]
	assert(b.begin_wave());b.queue.clear();b.hero_attack_cd=100
	b.spawn("opal")
	var e:Dictionary=b.enemies[0];e.hp=1000;e.progress=1.0;e.freeze=5.0
	assert(b.opal_warded(e));b.step(.01)
	assert(e.hp<1000 and e.etcher_time>0 and not b.opal_warded(e))
	var fx:Dictionary=b.etcher_pulse(t)
	assert(fx.kind=="etcher_mark" and fx.origin==Vector2(t.cell) and fx.target==b.point(e))
	var art:Texture2D=f.etcher_mark_texture(fx)
	assert(art.get_size()==Vector2(512,512) and f.etcher_mark_texture({"kind":"shot"})==null)
	var img:Image=art.get_image()
	if img.is_compressed():img.decompress()
	assert(img.detect_alpha()!=Image.ALPHA_NONE and img.get_used_rect().size.y>400)
	var at:Vector2=f.center(fx.target)
	var first:Rect2=f.etcher_mark_rect(at,64,1.0)
	var last:Rect2=f.etcher_mark_rect(at,64,0.0)
	assert(first.get_center().is_equal_approx(at) and last.get_center().is_equal_approx(at) and last.size.x>first.size.x)
	b.tick_fx(.35);assert(b.etcher_pulse(t).is_empty())
	assert(e.etcher_time>0)
	print("NATIVE_PAINTED_ETCHER_MARK PASS original lunar glyph on real ward strip, true transient expiry and persistent mark timer")
	quit()
