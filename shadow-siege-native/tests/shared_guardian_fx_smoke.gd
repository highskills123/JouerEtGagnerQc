extends SceneTree
func _initialize()->void:call_deferred("run")
func best(b:SiegeSharedBoard,seat:int,kind:String)->Vector2i:
	var chosen:=Vector2i(-1,-1);var score:float=-1
	var reach:=float(b.data.towers[kind].range)
	for x in range(b.extent.x):
		for y in range(b.extent.y):
			var p:=Vector2i(x,y)
			if not b.can_build_for(seat,p) or not b.tower_at(p).is_empty():continue
			var n:float=0
			for target in b.routes[seat]:
				if Vector2(p).distance_to(target)<=reach:n+=1
			if n>score:score=n;chosen=p
	assert(score>0)
	return chosen
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var m:=SiegeSharedMatch.new(catalog,2)
	for b in m.boards:
		for seat in range(2):
			for kind in ["prism","thunder","spirit"]:
				assert(b.place_for(seat,best(b,seat,kind),kind))
	var a:=SiegeSharedArena.new();root.add_child(a);a.size=Vector2(680,710);await process_frame
	assert(a.setup(SiegeSharedProjection.geometry(m.boards[0])))
	for seat in range(4):assert(m.submit(seat,{"seq":0,"op":"ready"}).ok)
	var seen:Dictionary={}
	for i in range(2000):
		m.advance_tick()
		var snap:=SiegeSharedProjection.snapshot(m,0);assert(a.apply_frame(snap))
		for f in snap.effects:
			var marker:=a.actors.guardian_beam_marker(f)
			if f.kind not in ["prism_beam","thunder_cast","thunder_jump"] or float(f.time)<=0.0:assert(marker.is_empty());continue
			assert(not marker.is_empty() and marker.kind==f.kind and marker.target.is_equal_approx(a.actors.at(f.target)) and marker.origin.is_equal_approx(a.actors.at(f.origin)))
			assert(marker.points[-1].is_equal_approx(marker.target) and is_equal_approx(marker.alpha,float(f.time)/float(f.duration)))
			if f.kind=="prism_beam":assert(marker.points.size()==2 and marker.points[0].distance_to(marker.origin)<=a.tile*.401)
			else:assert(marker.points.size()==6 and marker.points[0].is_equal_approx(marker.origin))
			seen[f.kind]=true
		if seen.has("prism_beam") and seen.has("thunder_cast"):break
		if m.finished:break
	assert(seen.has("prism_beam") and seen.has("thunder_cast"))
	a.queue_free();await process_frame
	print("NATIVE_SHARED_GUARDIAN_FX PASS actual paid Prism and Thunder, real authoritative endpoints, correct glow/bolt geometry and lifetime")
	quit()
