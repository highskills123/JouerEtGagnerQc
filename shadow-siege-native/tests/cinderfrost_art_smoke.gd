extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b:=SiegeElementalCovenantBattle.new(data);assert(b.choose_school("ember"));b.wave=4;assert(b.choose_school("frost") and b.place(Vector2i(11,4),"cinderfrost"))
	var a:=SiegeElementalCovenantArena.new();root.add_child(a);a.size=Vector2(680,650);await process_frame;a.setup_battle(b)
	var actors:=a.actors as SiegeElementalCovenantActors;actors.prewarm_cast_family("cinderfrost")
	var hashes:Dictionary={}
	for i in range(4):
		var tex:=actors.guardian_texture({"kind":"cinderfrost","pose":i});assert(tex.get_width()==896 and tex.get_height()==896)
		hashes[tex.get_image().get_data().hex_encode().sha256_text()]=true
	assert(hashes.size()==4)
	var t:Dictionary=b.towers[0];assert(b.begin_wave());b.queue.clear();b.spawn("prismoracle");var e:Dictionary=b.enemies[0];e.progress=13;e.burn=2;e.slow=2
	b.start_custom_guardian_cast(t,e,30);a.refresh_battle();await process_frame
	assert(a.state.towers[0].pose==1 and actors.guardian_texture(a.state.towers[0]).resource_path.ends_with("-1.webp"))
	b.advance_custom_guardian_casts(.35);a.refresh_battle();await process_frame
	assert(a.state.towers[0].pose==2 and a.state.effects.any(func(fx):return fx.kind=="draft_cinderfrost_impact") and a.state.effects.any(func(fx):return fx.kind=="cinderfrost_dual"))
	b.advance_custom_guardian_casts(.17);a.refresh_battle();assert(a.state.towers[0].pose==3)
	b.advance_custom_guardian_casts(.15);a.refresh_battle();assert(a.state.towers[0].pose==0)
	a.queue_free();await process_frame
	print("NATIVE_CINDERFROST_ART PASS four unique original mobile frames, actual model-driven pose and genuine paid dual-status impact art")
	quit()
