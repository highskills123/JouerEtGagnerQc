extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var art:Texture2D=scene.enemy_portrait("sphinx")
	var img:=art.get_image()
	if img.is_compressed():img.decompress()
	assert(art.get_width()==896 and art.get_height()==896 and img.detect_alpha()!=Image.ALPHA_NONE)
	for i in range(23):assert(scene.campaign.record_win(i,15,15))
	scene.start(23);await process_frame
	assert(scene.battle.map.waveQueues[-1].has("sphinx"))
	assert(scene.battle.begin_wave())
	scene.battle.spawn("sphinx")
	var e:Dictionary=scene.battle.enemies.back()
	assert(e.type=="sphinx" and e.max_hp>0 and scene.field.enemy_texture("sphinx")==art)
	assert("sphinx" in scene.battle.BOSS_TYPES and scene.battle.data.enemies.sphinx.leak==5)
	print("NATIVE_PAINTED_SPHINX PASS original boss portrait, campaign finale data and live rendered boss texture")
	quit()
