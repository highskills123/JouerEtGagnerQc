extends SceneTree
func _initialize()->void:call_deferred("run")
func best_pad(b:SiegeSharedBoard,seat:int,reach:float)->Vector2i:
	var best:=Vector2i(-1,-1);var best_score:float=-1
	for x in range(b.extent.x):
		for y in range(b.extent.y):
			var cell:=Vector2i(x,y)
			if not b.can_build_for(seat,cell) or not b.tower_at(cell).is_empty():continue
			var value:float=0
			for p in b.routes[seat]:
				if Vector2(cell).distance_to(p)<=reach:value+=1
			if value>best_score:best_score=value;best=cell
	assert(best_score>0)
	return best
func play(catalog:Dictionary,size:int)->void:
	var m:=SiegeSharedMatch.new(catalog,size)
	# Both actual boards receive affordable, equivalent ordinary formations.
	for board in m.boards:
		for seat in range(size):
			for i in range(5):
				var kind:="prism" if i==0 else "spirit"
				assert(board.place_for(seat,best_pad(board,seat,2.2 if i==0 else 2.65),kind))
	var a:=SiegeSharedArena.new();root.add_child(a);a.size=Vector2(680,710);await process_frame
	var geo:=SiegeSharedProjection.geometry(m.boards[0]);assert(a.setup(geo))
	assert(a.apply_frame(SiegeSharedProjection.snapshot(m,0)))
	var own_ids:Dictionary={}
	for t in a.actors.visible_tower_rows():
		own_ids[int(t.owner)]=true
		var art:=a.actors.guardian_texture(t);assert(art!=null and art.get_width()==768)
	assert(own_ids.size()==size and a.actors.visible_tower_rows().size()==size*5)
	var count:=a.terrain.update_count;var saw_arrow:=false;var saw_beam:=false;var saw_boss:=false;var saw_defeat:=false;var seen_poses:Dictionary={};var seen_enemy_motion:=false;var gate_phases:Dictionary={};var gate_lanes:Dictionary={};var boss_phases:Dictionary={}
	var last_enemy:Dictionary={}
	for i in range(SiegeSharedMatch.MAX_TICKS):
		if m.phase=="build":
			for seat in range(size*2):m.ready[seat]=true
		m.advance_tick()
		if i%3!=0 and not m.finished:continue
		var snap:=SiegeSharedProjection.snapshot(m,0)
		assert(a.apply_frame(snap) and a.actors.state==snap and a.terrain.update_count==count)
		var markers:=a.actors.gate_fx_markers()
		assert(markers.size()==snap.gate_pulses.size())
		for marker in markers:
			var lane:=int(marker.lane)
			gate_phases[int(marker.phase)]=true;gate_lanes[lane]=true
			assert(marker.gate==m.boards[0].routes[lane][0] and marker.point.is_equal_approx(a.point(marker.gate)) and marker.alpha>0.0 and marker.alpha<=1.0)
			var accepted:Array=snap.gate_pulses.filter(func(g):return int(g[0])==lane)
			assert(accepted.size()==1 and is_equal_approx(marker.alpha,clampf(float(accepted[0][1])/SiegeBattle.GATE_SPAWN_PULSE_TIME,0,1)))
		var arrivals:=a.actors.arrival_fx_markers()
		assert(arrivals.size()==snap.arrivals.size())
		for marker in arrivals:
			boss_phases[int(marker.phase)]=true
			var real_rows:Array=snap.arrivals.filter(func(r):return int(r.id)==int(marker.id))
			assert(real_rows.size()==1 and marker.kind==real_rows[0].kind and marker.lane==real_rows[0].lane and marker.point.is_equal_approx(a.actors.at(real_rows[0].at)))
			assert(is_equal_approx(marker.alpha,clampf(float(real_rows[0].time)/SiegeBattle.BOSS_ARRIVAL_TIME,0,1)))
		for t in a.actors.visible_tower_rows():
			var art:=a.actors.guardian_texture(t)
			assert(art!=null)
			seen_poses["%s:%d"%[t.kind,t.pose]]=true
		for e in a.actors.visible_enemy_rows():
			var art:=a.actors.enemy_texture(e);assert(art!=null and art.get_width()>0)
			assert(a.actors.at(e.at).is_equal_approx(a.point(Vector2(float(e.at[0]),float(e.at[1])))))
			if last_enemy.has(int(e.id)) and last_enemy[int(e.id)]!=e.at:seen_enemy_motion=true
			last_enemy[int(e.id)]=e.at
			if e.kind=="sovereign":
				assert(art.resource_path.contains("jade-sovereign"));saw_boss=true
		if not snap.projectiles.is_empty():saw_arrow=true
		if snap.effects.any(func(fx):return fx.kind=="prism_beam"):saw_beam=true
		if not snap.defeats.is_empty():saw_defeat=true
		if saw_arrow and saw_beam and saw_boss and saw_defeat and seen_enemy_motion and boss_phases.size()==3:break
		if m.finished:break
	assert(saw_arrow and saw_beam and saw_boss and saw_defeat and seen_enemy_motion)
	assert(gate_phases.size()==3 and gate_lanes.size()==size and boss_phases.size()==3)
	assert(seen_poses.has("spirit:0") and seen_poses.keys().any(func(k):return k.begins_with("spirit:") and k!="spirit:0"))
	a.set_zoom(2,Vector2(m.boards[0].shrine));a.focus_gate(0);await process_frame
	assert(a.actors.visible_tower_rows().size()<size*5)
	a.set_zoom(0);assert(a.actors.visible_tower_rows().size()==size*5)
	a.queue_free();await process_frame
	print("SHARED_ACTORS_REAL ",size," owners, real projectiles, beam, boss sprite and defeat, camera culling")
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	await play(catalog,2);await play(catalog,4)
	print("NATIVE_SHARED_ACTORS PASS original guardian/enemy sprite poses driven by actual accepted server frame, real effects, all actual gate/boss arrival phases and owner/camera")
	quit()
