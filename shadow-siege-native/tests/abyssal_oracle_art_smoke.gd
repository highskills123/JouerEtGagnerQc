extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b:=SiegeAbyssalBattle.new(data,"akira")
	var a:=SiegeAbyssalArena.new();root.add_child(a);a.size=Vector2(690,650);await process_frame;a.setup_battle(b);await process_frame
	var actor:=a.actors as SiegeAbyssalActors
	actor.prewarm_oracle();var signatures:Dictionary={}
	for pose in range(4):
		var tex:=actor.enemy_texture({"kind":"prismoracle","abyssal_oracle":true,"action_pose":pose})
		assert(tex.get_size()==Vector2(896,896) and tex.resource_path.ends_with("abyssal-oracle-hd-%d.webp"%pose))
		var im:=tex.get_image();assert(im.get_pixel(0,0).a<.05);signatures[hash(im.get_data())]=true
	assert(signatures.size()==4)
	# Isolated late-wave fixture, actual boss spawn and genuine timed seal.
	b.wave=14;b.cleared=14;b.map.waves=15;assert(b.begin_wave());b.queue.clear();b.spawn("prismoracle",0)
	var e:Dictionary=b.enemies[0]
	a.refresh_battle();assert(a.state.enemies[0].action_pose==0)
	b.hit(e,e.max_hp*.26,1.0,true);b.update_boss(e,.01);a.refresh_battle()
	assert(a.state.enemies[0].action_pose==1 and actor.enemy_texture(a.state.enemies[0]).resource_path.ends_with("-1.webp"))
	b.update_boss(e,2.9);a.refresh_battle()
	assert(a.state.enemies[0].action_pose==2 and actor.enemy_texture(a.state.enemies[0]).resource_path.ends_with("-2.webp"))
	assert(a.state.effects.any(func(fx):return fx.kind=="abyssal_gate_call" and Vector2(fx.target[0],fx.target[1])==b.alternate_path[0]))
	assert(a.state.enemies[1].lane==1 and a.state.enemies[2].lane==1)
	b.update_boss(e,.5);a.refresh_battle();assert(a.state.enemies[0].action_pose==3 and actor.enemy_texture(a.state.enemies[0]).resource_path.ends_with("-3.webp"))
	assert(a.actors.textures.has("abyssal-oracle-hd-3"))
	a.queue_free();await process_frame
	print("NATIVE_ABYSSAL_ORACLE_ART PASS original 896px four distinct poses selected from actual charge/release/recovery, real opposite gate effect and summoned foes")
	quit()
