extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for ruleset in [SiegeRankedDuel.RULESET,SiegeRankedDuel.MOONBRIDGE_RULESET,SiegeRankedDuel.THUNDERFORGE_RULESET]:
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
		assert(a.build_pads==expected and expected.size()>10)
		assert(b.place(expected[0],"blade"))
		a.apply_snapshot(duel.state_for(0))
		assert(not a.build_pads.has(expected[0]) and a.build_pads.size()==expected.size()-1)
		a.selected=expected[0];a.apply_snapshot(duel.state_for(0));assert(a.build_pads.is_empty())
		a.selected=Vector2i(-1,-1);a.build_hint_kind="";a.apply_snapshot(duel.state_for(0));assert(a.build_pads.is_empty())
		a.build_hint_kind="blade";b.gold=0;a.apply_snapshot(duel.state_for(0));assert(a.build_pads.is_empty())
		b.gold=gold;a.apply_snapshot(duel.state_for(0));assert(a.build_pads.size()==expected.size()-1)
		b.phase="lost";a.apply_snapshot(duel.state_for(0));assert(a.build_pads.is_empty())
		a.queue_free();await process_frame
	print("NATIVE_RANKED_BUILD_HINTS PASS exact snapshot marker locations agree with actual placement rules for every cell in all three arenas, hide on selected guardian, other modes, low gold and closed board")
	quit()
