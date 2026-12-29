extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var d:=SiegeRankedDuel.new(data)
	var a:=SiegeRankedArena.new();a.setup(data);root.add_child(a);a.size=Vector2(690,552);await process_frame
	var b:=d.boards[0]
	for t in [[4,2,"thunder"],[5,2,"glacier"],[7,2,"tide"],[4,3,"prism"],[2,3,"blade"],[7,0,"frost"]]:
		assert(d.submit(0,{"op":"place","seq":d.next_seq[0],"x":t[0],"y":t[1],"kind":t[2]}).ok)
	d.advance_tick();assert(d.submit(0,{"op":"ready","seq":d.next_seq[0]}).ok)
	var observed:Dictionary={}
	for i in range(SiegeRankedDuel.MAX_TICKS):
		if b.phase=="build" and b.wave>0:
			assert(d.submit(0,{"op":"ready","seq":d.next_seq[0]}).ok)
		d.advance_tick()
		var snap:=d.state_for(0);a.apply_snapshot(snap)
		for fx in snap.effects:
			if fx.kind not in ["glacier_strike","tide_pulse","prism_beam","thunder_cast","thunder_jump"]:continue
			var points:=a.guardian_effect_points(fx)
			assert(points[0]==a.point(Vector2(fx.x,fx.y)) and points[1]==a.point(Vector2(fx.tx,fx.ty)))
			var life:=a.effect_alpha(fx);assert(life>0.0 and life<=1.0)
			var art:=a.guardian_effect_art(fx)
			if fx.kind=="glacier_strike":assert(art.resource_path.ends_with("glacier-slash-vfx.webp"))
			elif fx.kind=="tide_pulse":assert(float(fx.radius)>0.0 and art.resource_path.ends_with("tide-pulse-painted.webp"))
			else:assert(art==null)
			observed[fx.kind]=true
		if observed.size()==5 or b.phase in ["lost","won"]:break
	assert(observed.size()==5,"Actual effects observed: "+str(observed))
	a.queue_free();await process_frame
	print("NATIVE_RANKED_GUARDIAN_FX PASS actual legal competitive attacks emit painted Glacier and Tide, Prism beam, Thunder strike and real chained jump, all mapped to exact authoritative endpoints and lifetime")
	quit()
