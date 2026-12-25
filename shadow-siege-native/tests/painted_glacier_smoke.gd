extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var art:Texture2D=scene.guardian_portrait("glacier")
	var img:Image=art.get_image()
	if img.is_compressed():img.decompress()
	assert(art.get_width()==640 and art.get_height()==640 and img.detect_alpha()!=Image.ALPHA_NONE)
	assert(art!=scene.guardian_portrait("frost"))
	scene.start(15,true);await process_frame
	assert(scene.frostspire_trial and scene.roster_buttons.glacier.icon==art and scene.field.guardian_texture("glacier")==art)
	assert(scene.battle.towers.any(func(t):return t.type=="glacier"))
	assert(scene.battle.begin_wave())
	var t:Dictionary=scene.battle.tower_at(Vector2i(1,4))
	scene.battle.spawn("lattice")
	var e:Dictionary=scene.battle.enemies.back();e.freeze=1.0
	var hp:float=e.hp;scene.battle.tower_hit(t,e,28.0)
	assert(is_equal_approx(hp-e.hp,42.0))
	print("NATIVE_PAINTED_GLACIER PASS actual roster, live fixed guardian, and 50% chilled damage")
	quit()
