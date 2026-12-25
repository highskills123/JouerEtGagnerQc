extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var art:Texture2D=scene.enemy_portrait("prismoracle")
	var img:=art.get_image()
	if img.is_compressed():img.decompress()
	assert(art.get_width()==896 and art.get_height()==896 and img.detect_alpha()!=Image.ALPHA_NONE and art!=scene.enemy_portrait("sphinx"))
	for i in range(24):assert(scene.campaign.record_win(i,15,15))
	scene.start(24);await process_frame
	assert(scene.battle.map.waveQueues[-1].has("prismoracle"))
	assert(scene.battle.begin_wave())
	scene.battle.spawn("prismoracle")
	var e:Dictionary=scene.battle.enemies.back()
	assert(e.type=="prismoracle" and e.max_hp>0 and scene.field.enemy_texture("prismoracle")==art)
	assert("prismoracle" in scene.battle.BOSS_TYPES and scene.battle.data.enemies.prismoracle.leak==5)
	print("NATIVE_PAINTED_ORACLE PASS distinct final boss art and live battlefield/codex texture")
	quit()
