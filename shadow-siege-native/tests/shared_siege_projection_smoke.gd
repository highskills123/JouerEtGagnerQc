extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for size in [2,4]:
		var m:=SiegeSharedMatch.new(catalog,size)
		var a:=m.boards[0];var b:=m.boards[1];var center:=a.shrine
		var geo:=SiegeSharedProjection.geometry(a)
		assert(geo.routes.size()==size and geo.extent.size()==2)
		for route in geo.routes:assert(route[-1]==geo.shrine)
		assert(a.place_for(0,center+Vector2i(-1,-1),"spirit"))
		assert(a.place_for(1,center+Vector2i(1,-1),"prism"))
		assert(b.place_for(0,center+Vector2i(-1,-1),"frost"))
		var s0:=SiegeSharedProjection.snapshot(m,0);var s1:=SiegeSharedProjection.snapshot(m,1);var rival:=SiegeSharedProjection.snapshot(m,size)
		assert(s0.towers.size()==2 and s1.towers.size()==2 and rival.towers.size()==1 and rival.towers[0].kind=="frost")
		assert(s0.towers[0].has("upgrade_cost") and not s1.towers[0].has("upgrade_cost"))
		assert(s1.towers[1].has("upgrade_cost") and not s0.towers[1].has("upgrade_cost"))
		assert(s0.gold==595 and s1.gold==620 and rival.gold==615)
		assert(not s0.has("rival_gold") and not s0.has("rival_towers") and not s0.has("accounts"))
		assert(s0.towers[0].has("cue"))
		for i in range(30):m.advance_tick()
		assert(not SiegeSharedProjection.snapshot(m,0).towers[0].has("cue"))
		# Real simulation: identical own-team enemy positions and actual
		# projectile/impact phases, never the opposing team's tower list.
		for i in range(size*2):m.submit(i,{"seq":0,"op":"ready"})
		m.advance_tick()
		var saw_arrow:=false;var saw_beam:=false;var saw_gate:=false
		for i in range(1700):
			m.advance_tick()
			var f:=SiegeSharedProjection.snapshot(m,0)
			var ally:=SiegeSharedProjection.snapshot(m,1)
			assert(f.enemies==ally.enemies and f.projectiles==ally.projectiles and f.effects==ally.effects and f.lives==ally.lives)
			assert(JSON.stringify(f).to_utf8_buffer().size()<SiegeSharedProjection.MAX_FRAME_BYTES)
			if not f.projectiles.is_empty():saw_arrow=true
			if f.effects.any(func(fx):return fx.kind=="prism_beam"):saw_beam=true
			if not f.gate_pulses.is_empty():saw_gate=true
			if saw_arrow and saw_beam and saw_gate:break
		assert(saw_arrow and saw_beam and saw_gate)
		assert(SiegeSharedProjection.snapshot(m,-1).is_empty())
		print("SHARED_PROJECTION_REAL ",size," peers observe same real enemy projectile and beam state")
	print("NATIVE_SHARED_PROJECTION PASS allied state consistency, authentic effects, private rival and own resource fields")
	quit()
