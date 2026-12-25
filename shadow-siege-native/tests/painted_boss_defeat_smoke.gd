extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame;scene.set_process(false)
	var b=scene.battle
	var f=scene.field
	var art:Texture2D=f.BOSS_DEFEAT_SHOCKWAVE
	assert(art.get_size()==Vector2(768,768))
	var img:Image=art.get_image()
	if img.is_compressed():img.decompress()
	assert(img.detect_alpha()!=Image.ALPHA_NONE and img.get_pixel(384,384).a<0.1)
	assert(img.get_used_rect().size.y>550)
	b.begin_wave();b.queue.clear();b.hero_attack_cd=100
	b.spawn("boss");b.spawn("scout")
	var boss:Dictionary=b.enemies[0];boss.progress=1.7
	var actual:Vector2=b.point(boss)
	b.hit(boss,100000.0);b.hit(b.enemies[1],100000.0);b.step(.05)
	assert(b.defeat_fx.size()==2 and b.kills==2)
	var ghost:Dictionary=b.defeat_fx[0] if b.defeat_fx[0].boss else b.defeat_fx[1]
	assert(ghost.position==actual and ghost.boss)
	var at:Vector2=f.center(actual)
	var first:Rect2=f.boss_defeat_shockwave_rect(at,64.0,f.defeat_opacity(ghost))
	assert(first.get_center().is_equal_approx(at))
	b.tick_fx(.35)
	var second:Rect2=f.boss_defeat_shockwave_rect(at,64.0,f.defeat_opacity(ghost))
	var echo:Rect2=f.boss_defeat_shockwave_rect(at,64.0,f.defeat_opacity(ghost),true)
	assert(second.size.x>first.size.x and echo.size.x<second.size.x)
	assert(second.get_center().is_equal_approx(at) and echo.get_center().is_equal_approx(at))
	b.tick_fx(1.0);assert(b.defeat_fx.is_empty() and b.kills==2)
	print("NATIVE_PAINTED_BOSS_DEFEAT PASS original 768px transparent radial art, expanding actual defeat, delayed echo and unchanged rewards")
	quit()
