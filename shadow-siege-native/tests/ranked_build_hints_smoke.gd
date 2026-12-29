extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for ruleset in [SiegeRankedDuel.RULESET,SiegeRankedDuel.MOONBRIDGE_RULESET,SiegeRankedDuel.THUNDERFORGE_RULESET,SiegeRankedDuel.CLOCKWORK_RULESET]:
		var duel:=SiegeRankedDuel.new(data,ruleset)
		var b:=duel.boards[0]
		var a:=SiegeRankedArena.new();a.setup(data,ruleset);root.add_child(a);a.size=Vector2(690,552);await process_frame
		a.build_hint_kind="blade";a.apply_snapshot(duel.state_for(0))
		var gold:=b.gold
		var expected:Array[Vector2i]=[]
		for y in range(8):
			for x in range(10):
				var cell:=Vector2i(x,y)
				if b.place(cell,"blade"):
					expected.append(cell);b.towers.clear();b.gold=gold
		assert(a.build_pads==expected and a.build_overlay.cells==expected and expected.size()>10)
		assert(a.build_overlay.mouse_filter==Control.MOUSE_FILTER_IGNORE and a.build_overlay.show_behind_parent)
		await process_frame;await process_frame
		var draw_count:=a.build_overlay.draw_count
		var recomputes:=a.build_candidate_recompute_count
		for i in range(30):
			duel.advance_tick();a.apply_snapshot(duel.state_for(0));await process_frame
		assert(a.build_overlay.draw_count==draw_count and a.build_overlay.cells==expected and a.build_candidate_recompute_count==recomputes)
		# Gold may change but not the selected guardian affordability band.
		b.gold=gold-1;a.apply_snapshot(duel.state_for(0));assert(a.build_candidate_recompute_count==recomputes)
		b.gold=gold
		assert(b.place(expected[0],"blade"))
		a.apply_snapshot(duel.state_for(0))
		assert(not a.build_pads.has(expected[0]) and a.build_pads.size()==expected.size()-1 and a.build_candidate_recompute_count==recomputes+1)
		await process_frame;await process_frame
		assert(a.build_overlay.cells==a.build_pads and a.build_overlay.draw_count>=draw_count)
		draw_count=a.build_overlay.draw_count
		a.size=Vector2(720,576);await process_frame;await process_frame
		assert(a.build_overlay.size==a.size and a.build_overlay.draw_count>=draw_count and a.build_candidate_recompute_count==recomputes+1)
		a.selected=expected[0];a.apply_snapshot(duel.state_for(0));assert(a.build_pads.is_empty())
		a.selected=Vector2i(-1,-1);a.build_hint_kind="";a.apply_snapshot(duel.state_for(0));assert(a.build_pads.is_empty())
		a.build_hint_kind="blade";b.gold=0;a.apply_snapshot(duel.state_for(0));assert(a.build_pads.is_empty())
		b.gold=gold;a.apply_snapshot(duel.state_for(0));assert(a.build_pads.size()==expected.size()-1)
		b.phase="lost";a.apply_snapshot(duel.state_for(0));assert(a.build_pads.is_empty())
		# Exact sale/low-gold restoration and a different selected kind invalidate.
		b.phase="build";b.gold=gold;b.towers.clear();a.selected=Vector2i(-1,-1);a.build_hint_kind="frost";a.apply_snapshot(duel.state_for(0))
		assert(a.build_pads==expected and a.build_pads==a.available_build_pads())
		var before_live:=a.build_candidate_recompute_count
		b.phase="wave";a.apply_snapshot(duel.state_for(0))
		assert(a.build_candidate_recompute_count==before_live and a.build_pads==expected)
		a.queue_free();await process_frame
	print("NATIVE_RANKED_BUILD_HINTS PASS exact snapshot marker locations agree with actual placement rules for every cell in all four arenas, hide on selected guardian, other modes, low gold and closed board; unchanged candidate list and draw commands cached across 30 snapshots, real gold/placement/selection/phase invalidation")
	quit()
