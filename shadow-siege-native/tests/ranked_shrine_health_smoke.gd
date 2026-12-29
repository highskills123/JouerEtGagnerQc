extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for rules in [SiegeRankedDuel.RULESET,SiegeRankedDuel.CLOCKWORK_RULESET]:
		var d:=SiegeRankedDuel.new(data,rules)
		var a:=SiegeRankedArena.new();a.setup(data,rules);root.add_child(a);a.size=Vector2(690,552);await process_frame
		assert(a.shrine_health_rows().is_empty())
		var b:=d.boards[0]
		a.apply_snapshot(d.state_for(0))
		assert(a.shrine_health_rows().size()==1 and a.shrine_health_rows()[0].lives==10)
		assert(d.submit(0,{"op":"ready","seq":0}).ok)
		var seen:Dictionary={}
		for i in range(SiegeRankedDuel.MAX_TICKS):
			var before:=b.lives
			d.advance_tick()
			if b.phase=="build":
				assert(d.submit(0,{"op":"ready","seq":d.next_seq[0]}).ok)
			var snap:=d.state_for(0);a.apply_snapshot(snap)
			var rows:=a.shrine_health_rows()
			assert(rows.size()==1 and rows[0].cell==Vector2i(b.path[-1]) and rows[0].lives==b.lives)
			assert(rows[0].critical==(b.lives<=3))
			assert(rows[0].tint==(Color("#9de9e8") if b.lives>6 else (Color("#ffd191") if b.lives>3 else Color("#ff846e"))))
			seen[b.lives]=true
			if b.lives<before:
				var actual:=false
				for fx in snap.effects:
					if fx.kind=="shrine_hit" and int(fx.loss)==before-b.lives:actual=true
				assert(actual)
			if b.phase=="lost":break
		assert(seen.has(10) and seen.has(0) and seen.size()>=5 and b.phase=="lost")
		var bad:=d.state_for(0);bad["lives"]=-1;a.apply_snapshot(bad);assert(a.shrine_health_rows().is_empty())
		a.queue_free();await process_frame
	print("NATIVE_RANKED_SHRINE_HEALTH PASS full to zero from real breaches, actual shared sanctuary endpoint, unique ring, color bands and critical marker, invalid snapshot no false reading")
	quit()
