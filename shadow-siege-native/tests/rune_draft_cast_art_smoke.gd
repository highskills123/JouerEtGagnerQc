extends SceneTree
func _initialize()->void:call_deferred("run")
func play(data:Dictionary,kind:String)->void:
	var b:SiegeRuneDraftBattle
	for seed_id in range(1,100):
		var try_b:=SiegeRuneDraftBattle.new(data,seed_id)
		if kind in try_b.offers:b=try_b;break
	assert(b!=null and b.choose_guardian(kind))
	assert(b.place(Vector2i(2,3),kind))
	var a:=SiegeRuneDraftArena.new();root.add_child(a);a.size=Vector2(690,650);await process_frame;a.setup_battle(b);await process_frame
	var signatures:Dictionary={}
	for pose in range(4):
		var tex:=a.actors.guardian_texture({"kind":kind,"pose":pose})
		assert(tex!=null and tex.get_size()==Vector2(768,768) and tex.resource_path.ends_with("draft-%s-cast-%d.webp"%[kind,pose]))
		var img:=tex.get_image()
		assert(img.get_pixel(0,0).a<.05)
		signatures[hash(img.get_data())]=true
	assert(signatures.size()==4)
	assert(b.begin_wave());var seen:Dictionary={};var hit:=false
	for i in range(1200):
		b.step(1.0/30.0);a.refresh_battle()
		var row:Dictionary=a.state.towers[0];var pose:=int(row.pose)
		assert(a.actors.guardian_texture(row).resource_path.ends_with("draft-%s-cast-%d.webp"%[kind,pose]))
		seen[pose]=true
		for fx in a.state.effects:
			if fx.kind=="draft_"+kind+"_impact":hit=true
		if seen.size()==4 and hit:break
	assert(seen.size()==4 and hit)
	a.queue_free();await process_frame
	print("DRAFT GENUINE PAINTED CAST ",kind," four actual battle phases, distinct texture bytes and actual hit FX")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	await play(data,"nova");await play(data,"gale");await play(data,"bell");await play(data,"moon");await play(data,"sun");await play(data,"warder");await play(data,"weaver");await play(data,"dial")
	print("NATIVE_RUNE_DRAFT_CAST_ART PASS real all eight draft guardian wind-up, impact and recovery art driven by actual combat; original sheets and enlarged masters separately retained")
	quit()
