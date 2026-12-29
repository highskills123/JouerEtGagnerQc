extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for rules in [SiegeRankedDuel.RULESET,SiegeRankedDuel.CLOCKWORK_RULESET]:
		var d:=SiegeRankedDuel.new(data,rules)
		var a:=SiegeRankedArena.new();a.setup(data,rules);root.add_child(a);a.size=Vector2(690,552);await process_frame
		var b:=d.boards[0]
		assert(not d.state_for(0).has("gate_pulses"))
		b.spawn("scout",1)
		assert(not d.state_for(0).has("gate_pulses")) # generic summons never pulse gates
		b.enemies.clear()
		assert(d.submit(0,{"op":"ready","seq":d.next_seq[0]}).ok)
		var seen:Dictionary={}
		var observed_expiry:=false
		for i in range(180):
			d.advance_tick()
			var snap:=d.state_for(0)
			assert(not d.state_for(1).has("gate_pulses"))
			a.apply_snapshot(snap)
			var rows:=a.gate_pulse_rows()
			assert(rows.size()==b.gate_spawn_pulses.size())
			for row in rows:
				assert(row.cell==b.enemy_route({"lane":row.lane})[0])
				assert(is_equal_approx(float(row.alpha),float(b.gate_spawn_pulses[row.lane])/SiegeBattle.GATE_SPAWN_PULSE_TIME))
				if not seen.has(row.lane):
					var real_spawn:=false
					for enemy in b.enemies:
						if int(enemy.lane)==int(row.lane) and enemy.progress<.2:real_spawn=true
					assert(real_spawn)
					seen[row.lane]=true
			if seen.size()>0 and rows.is_empty():observed_expiry=true
		assert(seen.size()==2 and observed_expiry)
		assert(a.gate_pulse_tint(0)!=a.gate_pulse_tint(1))
		var invalid:=d.state_for(0);invalid["gate_pulses"]=[[99,.3],[0,-1],[1,1.0],[.2,.2],[1.0,.3],[1,.2]]
		a.apply_snapshot(invalid)
		assert(a.gate_pulse_rows().size()==1 and int(a.gate_pulse_rows()[0].lane)==1)
		a.queue_free();await process_frame
	print("NATIVE_RANKED_GATE_SPAWN PASS actual queued enemy spawns on both lanes, own-board pulse/expiry, no summon false positives, exact connected inlet and distinct lane tint, old snapshots compatible")
	quit()
