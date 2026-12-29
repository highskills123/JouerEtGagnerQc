extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var d:=SiegeRankedDuel.new(data)
	var a:=SiegeRankedArena.new();a.setup(data);root.add_child(a);a.size=Vector2(690,552);await process_frame
	for seat in range(2):
		for t in [[4,2,"spirit"],[5,2,"frost"],[7,2,"tide"],[7,0,"spirit"],[2,3,"blade"],[4,3,"prism"]]:
			assert(d.submit(seat,{"op":"place","seq":d.next_seq[seat],"x":t[0],"y":t[1],"kind":t[2]}).ok)
	d.advance_tick()
	assert(d.submit(0,{"op":"move","seq":d.next_seq[0],"x":4,"y":0}).ok)
	assert(d.submit(1,{"op":"move","seq":d.next_seq[1],"x":0,"y":2}).ok)
	for seat in range(2):assert(d.submit(seat,{"op":"ready","seq":d.next_seq[seat]}).ok)
	var seen:Dictionary={}
	for i in range(1300):
		d.advance_tick()
		for seat in range(2):
			var b:=d.boards[seat]
			var snap:=d.state_for(seat)
			for row in snap.towers:
				var t:=b.tower_at(Vector2i(int(row.x),int(row.y)))
				if int(row.pose)<0:assert(not row.has("face"));continue
				var expect:int=1
				match str(row.kind):
					"blade":
						if b.blade_strikes.has(t.id) and float(b.blade_strikes[t.id].target.x)<float(t.cell.x):expect=-1
					"spirit","frost","flame":
						if b.archer_draws.has(t.id) and float(b.archer_draws[t.id].target.x)<float(t.cell.x):expect=-1
					"prism":
						if row.pose>0:expect=int(b.prism_direction(t))
					"tide":
						if row.pose>0:expect=int(b.tide_direction(t))
				assert(a.actor_facing(row)==expect and row.has("face")==(expect<0))
				seen[str(row.kind)+":"+str(expect)]=true
			var hero:Dictionary=snap.hero
			if int(hero.pose)>=0:
				var expect:=-1 if float(b.hero_swing.target.x)<float(b.hero_swing.origin.x) else 1
				assert(a.actor_facing(hero)==expect and hero.has("face")==(expect<0));seen["hero:"+str(expect)]=true
			else:assert(not hero.has("face"))
		if d.finished or (seen.has("hero:-1") and seen.has("hero:1") and seen.has("spirit:-1") and seen.has("spirit:1") and seen.has("prism:-1") and seen.has("blade:-1")):break
	assert(seen.has("hero:-1") and seen.has("hero:1") and seen.has("spirit:-1") and seen.has("spirit:1"),str(seen))
	var second:=SiegeRankedDuel.new(data)
	for t in [[4,2,"thunder"],[5,2,"glacier"],[7,2,"tide"],[4,3,"prism"],[2,3,"blade"],[7,0,"frost"]]:
		assert(second.submit(0,{"op":"place","seq":second.next_seq[0],"x":t[0],"y":t[1],"kind":t[2]}).ok)
	second.advance_tick();assert(second.submit(0,{"op":"ready","seq":second.next_seq[0]}).ok)
	var actual:Dictionary={}
	for i in range(SiegeRankedDuel.MAX_TICKS):
		if second.boards[0].phase=="build" and second.boards[0].wave>0:assert(second.submit(0,{"op":"ready","seq":second.next_seq[0]}).ok)
		second.advance_tick()
		var b:=second.boards[0]
		var snap:=second.state_for(0)
		for row in snap.towers:
			if row.pose<=0 or row.kind not in ["glacier","thunder","tide","prism"]:continue
			var t:=b.tower_at(Vector2i(int(row.x),int(row.y)))
			var expect:=1
			match str(row.kind):
				"glacier":expect=int(b.glacier_direction(t))
				"thunder":expect=int(b.thunder_direction(t))
				"tide":expect=int(b.tide_direction(t))
				"prism":expect=int(b.prism_direction(t))
			assert(a.actor_facing(row)==expect)
			actual[row.kind]=true
		if actual.size()==4:break
	assert(actual.size()==4,str(actual))
	assert(a.actor_facing({"pose":2})==1 and a.actor_facing({"pose":-1,"face":-1})==1)
	a.queue_free();await process_frame
	print("NATIVE_RANKED_ATTACK_FACING PASS actual two-seat sword and archer attack poses face both true targets, sparse legacy default, other guardians use same real battle direction")
	quit()
