extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var d:=SiegeRankedDuel.new(data,SiegeRankedDuel.CLOCKWORK_RULESET)
	var b:=d.boards[0]
	var a:=SiegeRankedArena.new();a.setup(data,SiegeRankedDuel.CLOCKWORK_RULESET);root.add_child(a);a.size=Vector2(690,552);await process_frame
	var pad:=Vector2i(4,2)
	assert(d.submit(0,{"op":"place","seq":0,"x":pad.x,"y":pad.y,"kind":"spirit"}).ok)
	a.selected=pad
	var before:=b.towers[0].duplicate(true);var gold:=b.gold
	var snap:=d.state_for(0);var t:Dictionary=snap.towers[0];var preview:Array=t.upgrade_preview
	assert(b.towers[0]==before and b.gold==gold and preview.size()==3)
	assert(is_equal_approx(float(preview[1]),b.guardian_interval(b.towers[0])))
	assert(preview[0]>t.range and preview[2]<preview[1])
	a.apply_snapshot(snap);assert(is_equal_approx(a.selected_upgrade_range(),float(preview[0])))
	var poor:=snap.duplicate(true);poor.gold=0;a.apply_snapshot(poor);assert(a.selected_upgrade_range()==0.0)
	d.advance_tick();assert(d.submit(0,{"op":"upgrade","seq":1,"x":pad.x,"y":pad.y}).ok)
	var upgraded:Dictionary=d.state_for(0).towers[0]
	assert(is_equal_approx(float(preview[0]),float(upgraded.range)) and is_equal_approx(float(preview[2]),b.guardian_interval(b.towers[0])))
	assert(b.gold==gold-int(t.upgrade_cost) and int(upgraded.level)==2)
	a.apply_snapshot(d.state_for(0));assert(a.selected_upgrade_range()>a.selected_range())
	assert(d.submit(0,{"op":"ready","seq":2}).ok)
	var live:=d.state_for(0);a.apply_snapshot(live)
	assert(not live.towers[0].has("upgrade_preview") and a.selected_upgrade_range()==0.0)
	assert(d.state_for(1).towers.is_empty())
	assert(b.towers[0].level==2)
	a.queue_free();await process_frame
	print("NATIVE_RANKED_UPGRADE_PREVIEW PASS authoritative range and interval exactly match actual next-level upgrade, no mutation or charge during preview, affordability and live-wave snapshot remain lean")
	quit()
