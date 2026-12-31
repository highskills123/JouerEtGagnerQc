extends SceneTree
func _initialize()->void:call_deferred("run")
func command(m:SiegeVanguardMatch,seat:int,op:String,fields:Dictionary={})->Dictionary:
	var row={"seq":m.next_seq[seat],"op":op};row.merge(fields);return m.submit(seat,row)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var locked:=SiegeVanguardMatch.new(data,1)
	assert(not command(locked,0,"recruit",{"kind":"dawnkeeper","slot":7}).ok)
	assert(locked.boards[0].seat_gold[0]==600 and not SiegeVanguardProjection.snapshot(locked,0).vanguard.roles.has("dawnkeeper"))
	var m:=SiegeVanguardMatch.new(data,2,"classic",true)
	var own:=m.boards[0] as SiegeVanguardBoard
	# Actual paid formation and normal incoming enemies cause the injury;
	# no injected damage or credits for this part of the proof.
	for seat in range(4):
		for pair in [[6,"bulwark"],[7,"dawnkeeper"],[8,"ranger"]]:
			assert(command(m,seat,"recruit",{"kind":pair[1],"slot":pair[0]}).ok)
		assert(m.boards[m.team_of(seat)].seat_gold[seat%2]==160)
		assert(command(m,seat,"ready").ok)
	m.advance_tick()
	assert(m.phase=="wave")
	var saw:=false
	var pose_seen:=false
	var healed_frame:Dictionary={}
	var geometry:=SiegeVanguardProjection.geometry(own)
	assert(geometry.support_roster and SiegeVanguardWire.geometry(geometry))
	for tick in range(7000):
		m.advance_tick()
		if own.healing_casts>0:
			saw=true
			var frame:=SiegeVanguardProjection.snapshot(m,0)
			assert(SiegeVanguardWire.frame(frame,geometry) and frame.vanguard.roles.has("dawnkeeper"))
			for row in frame.fighters:
				if row.kind=="dawnkeeper" and row.mode=="attack" and row.pose==2:pose_seen=true
			if frame.effects.any(func(e):return e.kind=="vanguard_heal"):healed_frame=frame
			for f in own.fighters:assert(float(f.hp)<=float(f.max_hp)+.001)
		if m.phase!="wave":break
	assert(m.phase=="build" and saw and own.healing_done>0 and own.healing_casts>0 and not healed_frame.is_empty() and pose_seen)
	print("DAWNKEEPER actual first wave ",own.healing_casts," casts ",own.healing_done," HP")
	var identity:=SiegeRankedLadder.new("user://dawnkeeper-experimental-identity.json")
	var accounts:Array=[]
	for i in range(4):accounts.append(identity.register("Support Player %d"%i).id)
	var ladder:=SiegeVanguardLadder.new(identity,"user://dawnkeeper-experimental-ladder.json")
	m.forfeit(2);m.forfeit(3);m.advance_tick()
	assert(m.finished and m.result.support_roster and m.result.healing_casts[0]>0 and SiegeVanguardWire.result(m.result,SiegeVanguardProjection.snapshot(m,0)))
	assert(ladder.record_match("%032x"%1,accounts,m).is_empty() and ladder.ledger.is_empty())
	# Targeted invariant test: same owner, living combat ally only; two
	# healers cannot double heal the same recipient in the same interval.
	var test:=SiegeVanguardBoard.new(data,2,"classic",true)
	assert(test.recruit(0,6,"bulwark") and test.recruit(0,7,"dawnkeeper") and test.recruit(0,8,"dawnkeeper") and test.recruit(1,6,"bulwark"))
	var tank:=test.fighter_in_slot(0,6)
	var a:=test.fighter_in_slot(0,7)
	var b:=test.fighter_in_slot(0,8)
	var remote:=test.fighter_in_slot(1,6)
	assert(test.wounded_ally(a).is_empty())
	tank.hp=200.0;remote.hp=100.0
	assert(test.wounded_ally(a).id==tank.id)
	a.heal_target=tank.id;b.heal_target=tank.id
	test.release_heal(a);var after:float=tank.hp
	test.release_heal(b)
	assert(after==245.0 and tank.hp==245.0 and remote.hp==100.0 and test.healing_casts==1)
	tank.hp=0.0;test.heal_recovery.clear();a.heal_target=tank.id;test.release_heal(a)
	assert(tank.hp==0.0 and test.healing_casts==1)
	a.hp=50.0;b.heal_target=a.id;test.release_heal(b)
	assert(a.hp==50.0 and test.healing_casts==1)
	tank.hp=440.0;a.heal_target=tank.id;test.release_heal(a)
	assert(tank.hp==450.0 and test.healing_done==55.0)
	var base_geometry:=SiegeVanguardProjection.geometry(locked.boards[0])
	assert(not base_geometry.has("support_roster") and not SiegeVanguardWire.frame(healed_frame,base_geometry))
	print("DAWNKEEPER PASS actual paid healing pose2, nonstacking, no revive/cross-road/support healing, capped effects and ranked roster isolation")
	quit()
