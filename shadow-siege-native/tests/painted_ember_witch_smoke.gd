extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var art:Texture2D=scene.guardian_portrait("flame")
	var img:Image=art.get_image()
	if img.is_compressed():img.decompress()
	assert(art.get_width()==384 and art.get_height()==384 and img.detect_alpha()!=Image.ALPHA_NONE)
	assert(art!=scene.guardian_portrait("frost"))
	scene.start(16,true);await process_frame
	assert(scene.emberglass_trial and scene.roster_buttons.flame.icon==art and scene.field.guardian_texture("flame")==art)
	assert(scene.battle.towers.any(func(t):return t.type=="flame"))
	assert(scene.battle.begin_wave())
	var t:Dictionary=scene.battle.tower_at(Vector2i(2,4))
	scene.battle.spawn("rime")
	var e:Dictionary=scene.battle.enemies.back();e.freeze=1.0
	assert(scene.battle.rime_guarded(e));scene.battle.tower_hit(t,e,26.0)
	assert(e.burn>0 and not scene.battle.rime_guarded(e))
	print("NATIVE_PAINTED_EMBER_WITCH PASS live fixed guardian, real flame counter, shared art in roster")
	quit()
