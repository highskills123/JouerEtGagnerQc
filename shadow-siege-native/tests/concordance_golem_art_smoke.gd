extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b:=SiegeElementalCovenantBattle.new(data);assert(b.choose_school("ember"));b.wave=4;assert(b.choose_school("frost"))
	assert(b.place(Vector2i(11,4),"flame") and b.place(Vector2i(11,6),"frost"))
	var a:=SiegeElementalCovenantArena.new();root.add_child(a);a.size=Vector2(680,650);await process_frame;a.setup_battle(b)
	var actors:=a.actors as SiegeElementalCovenantActors;var hashes:Dictionary={}
	for i in range(4):
		var tex:=actors.texture("concordance-golem-hd-%d"%i);assert(tex.get_width()==896 and tex.get_height()==896);hashes[tex.get_image().get_data().hex_encode().sha256_text()]=true
	assert(hashes.size()==4)
	assert(b.begin_wave());b.queue.clear();b.spawn("concordance",0);var e:Dictionary=b.enemies[0]
	a.refresh_battle();assert(actors.enemy_texture(a.state.enemies[0]).resource_path.ends_with("-0.webp"))
	for i in range(50):
		b.step(.03);a.refresh_battle()
		if actors.enemy_texture(a.state.enemies[0]).resource_path.ends_with("-1.webp"):break
	assert(actors.enemy_texture(a.state.enemies[0]).resource_path.ends_with("-1.webp"))
	b.tower_hit(b.towers[0],e,3);b.tower_hit(b.towers[1],e,3);a.refresh_battle();await process_frame
	assert(not a.state.enemies[0].concordance_ward and actors.enemy_texture(a.state.enemies[0]).resource_path.ends_with("-3.webp"))
	assert(a.state.effects.any(func(fx):return fx.kind=="concordance_ward_break"))
	for i in range(60):
		b.step(.03);a.refresh_battle()
		if actors.enemy_texture(a.state.enemies[0]).resource_path.ends_with("-2.webp"):break
	assert(actors.enemy_texture(a.state.enemies[0]).resource_path.ends_with("-2.webp"))
	a.queue_free();await process_frame
	print("NATIVE_CONCORDANCE_GOLEM_ART PASS four unique real original intact/exposed walking poses driven by movement and true link ward break")
	quit()
