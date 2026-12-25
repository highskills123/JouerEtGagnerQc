extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	assert(scene.campaign.record_win(0,15,15) and scene.campaign.record_win(1,15,15))
	assert(scene.campaign.equip_skin("guardian","moon"))
	scene.start(0);await process_frame
	var b=scene.battle;var f=scene.field
	assert(b.place(Vector2i(1,1),"spirit") and b.begin_wave());b.queue.clear();b.hero_attack_cd=100;b.spawn("scout")
	var e:Dictionary=b.enemies[0];e.hp=1000;e.max_hp=1000;e.freeze=2.0
	b.step(.01);b.step(.14);assert(b.arrows.is_empty() and e.hp==1000)
	b.step(.12)
	assert(b.arrows.size()==1 and e.hp==1000)
	assert(f.arrow_projectile_texture(b.arrows[0].source)==f.MOON_ARROW_ART)
	assert(f.arrow_projectile_texture({"type":"other"})==f.ARROW_PROJECTILE_ART)
	b.step(.11);assert(b.arrows.size()==1 and e.hp==1000)
	b.step(.16);assert(b.arrows.is_empty() and e.hp<1000)
	assert(b.attack_fx.any(func(fx):return fx.kind=="arrow_impact" and fx.color==Color("#b6dfff")))
	var art:Texture2D=f.MOON_ARROW_ART
	var pixels:=art.get_image()
	assert(art.get_size()==Vector2(768,256) and pixels.detect_alpha()!=Image.ALPHA_NONE and art!=f.ARROW_PROJECTILE_ART)
	print("NATIVE_MOON_ARROW PASS distinct matching painted lunar arrow in actual flight, damage and color matched impact only at arrival")
	quit()
