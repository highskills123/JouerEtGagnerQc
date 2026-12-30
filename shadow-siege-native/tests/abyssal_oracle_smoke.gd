extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var before:=JSON.stringify(data)
	var b:=SiegeAbyssalBattle.new(data,"akira")
	assert(b.wave_queue(15).back()=="prismoracle" and b.data.enemies.prismoracle.name=="Abyssal Oracle" and JSON.stringify(data)==before)
	# Explicit isolated late-wave boss fixture for the genuine seal resolver.
	# Not a claimed fifteen-wave completion.
	b.wave=14;b.cleared=14;b.map.waves=15;assert(b.begin_wave())
	b.queue.clear();b.spawn("prismoracle",0)
	var e:Dictionary=b.enemies[0]
	assert(b.oracle_pose(e)==0 and e.lane==0)
	b.hit(e,e.max_hp*.26,1.0,true);b.update_boss(e,.01)
	assert(e.boss_phase==1 and e.oracle_charge>0 and b.oracle_pose(e)==1)
	var projected:=SiegeLocalCombatProjection.snapshot(b)
	assert(projected.enemies[0].abyssal_oracle and projected.enemies[0].action_pose==1 and projected.enemies[0].seal_required==2)
	b.update_boss(e,2.9)
	assert(b.abyssal_reinforcements==2 and b.enemies.size()==3 and e.shield>0 and b.oracle_pose(e)==2)
	for i in range(1,3):assert(b.enemies[i].lane==1 and b.enemies[i].progress==0 and b.point(b.enemies[i])==b.alternate_path[0])
	assert(b.gate_spawn_pulses.has(1) and b.attack_fx.any(func(fx):return fx.kind=="abyssal_gate_call" and fx.target==b.alternate_path[0]))
	b.resolve_oracle_seal(e);assert(b.abyssal_reinforcements==2 and b.oracle_seals_released==1)
	b.update_boss(e,.5);assert(b.oracle_pose(e)==3)
	b.hit(e,e.max_hp*.36,1.0,true);b.update_boss(e,.8)
	assert(e.boss_phase==2 and e.oracle_charge>0)
	assert(b.cast(Vector2i(b.point(e).round())) and e.oracle_charge==0 and b.abyssal_interrupts==1 and b.abyssal_reinforcements==2 and b.oracle_pose(e)==3)
	var campaign:=SiegeBattle.new(data,24,"nightmare","akira")
	campaign.begin_wave();campaign.queue.clear();campaign.spawn("prismoracle");var old:=campaign.enemies[0]
	campaign.hit(old,old.max_hp*.26,1.0,true);campaign.update_boss(old,.01);campaign.update_boss(old,2.9)
	assert(campaign.enemies.size()==1 and old.shield>0 and JSON.stringify(data)==before)
	print("NATIVE_ABYSSAL_ORACLE PASS actual timed failed seal summons two opposite-gate enemies; hero skill interrupts next seal, no duplicate, original campaign unchanged")
	quit()
