extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	for i in range(4):assert(scene.campaign.record_win(i,15,15))
	scene.start(0);await process_frame;scene.set_process(false)
	var b=scene.battle
	var f=scene.field
	assert(b.place(Vector2i(1,1),"tide"))
	var t:Dictionary=b.towers[0]
	assert(b.begin_wave())
	b.queue.clear();b.hero_attack_cd=100
	b.spawn("scout");b.spawn("scout")
	var e:Dictionary=b.enemies[0];e.hp=1000;e.progress=1.0;e.freeze=5.0
	var other:Dictionary=b.enemies[1];other.hp=1000;other.progress=1.5;other.freeze=5.0
	b.step(.01)
	assert(e.hp<1000 and other.hp<1000 and e.slow>0 and other.slow>0)
	var fx:Dictionary=b.tide_pulse(t)
	assert(fx.kind=="tide_pulse" and fx.origin==Vector2(t.cell) and (fx.target==b.point(e) or fx.target==b.point(other)))
	assert(fx.radius==b.data.towers.tide.tideRadius)
	var art:Texture2D=f.tide_pulse_art_texture(fx)
	assert(art.get_size()==Vector2(768,768) and f.tide_pulse_art_texture({"kind":"shot"})==null)
	var img:Image=art.get_image()
	if img.is_compressed():img.decompress()
	assert(img.detect_alpha()!=Image.ALPHA_NONE and img.get_pixel(384,384).a<.1)
	var first:Vector2=f.tide_pulse_extent(fx,1.0,60,72)
	var end:Vector2=f.tide_pulse_extent(fx,0.0,60,72)
	assert(end.is_equal_approx(Vector2(60,72)*float(fx.radius)*2.0))
	assert(first.is_equal_approx(end*.20))
	b.tick_fx(.45);assert(b.tide_pulse(t).is_empty())
	print("NATIVE_PAINTED_TIDE_PULSE PASS actual two-target slow and damage, painted hollow wave, correct resized radius and live expiry")
	quit()
