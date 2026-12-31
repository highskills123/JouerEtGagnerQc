extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var variant:=SiegeVanguardBoard.FOUNDRY_DUEL
	assert(SiegeVanguardBoard.valid_variant(1,variant) and not SiegeVanguardBoard.valid_variant(2,variant) and not SiegeVanguardBoard.valid_variant(4,variant))
	# No ranked or authenticated room rules are changed by this first offline release.
	assert(not SiegeVanguardLabServer.variant_valid(variant,1) and SiegeVanguardLabServer.private_variant_valid(variant,1))
	var p:=SiegeVanguardPractice.new(data,1,variant);var m:=p.game;var b:=m.boards[0] as SiegeVanguardBoard
	var r:Array=b.routes[0];assert(b.extent==Vector2i(15,19) and b.shrine==Vector2i(7,18) and r.size()==47 and r[0]==Vector2(7,0) and r[-1]==Vector2(7,18))
	assert(m.boards[1].routes==b.routes and b.formation_slots(0).size()==41 and b.formation_slots(0)[-1]==44)
	var distinct:Dictionary={};var turns:int=0
	for i in range(r.size()):
		assert(not distinct.has(r[i]));distinct[r[i]]=true
		assert(Rect2(Vector2.ZERO,Vector2(b.extent)).has_point(r[i]))
		if i>0:assert(r[i-1].distance_to(r[i])==1.0)
		if i>=2 and r[i]-r[i-1]!=r[i-1]-r[i-2]:turns+=1
	assert(turns==8 and r!=SiegeVanguardBoard.portrait_route())
	var g:=SiegeVanguardProjection.geometry(b);assert(SiegeVanguardWire.geometry(g) and SiegeVanguardWire.frame(p.frame(),g))
	var bad:=g.duplicate(true);bad.routes[0][8]=[11,8];assert(not SiegeVanguardWire.geometry(bad))
	bad=g.duplicate(true);bad.arena_variant="emerald-stair";assert(not SiegeVanguardWire.geometry(bad))
	bad=g.duplicate(true);bad.formation_slots[0][-1]=45;assert(not SiegeVanguardWire.geometry(bad))
	assert(not p.human("recruit",{"slot":45,"kind":"vanguard"}) and p.frame().gold==600)
	p.advance(1.0/30.0)
	for pair in [[34,"bulwark"],[36,"ranger"],[38,"arcanist"],[40,"vanguard"]]:assert(p.human("recruit",{"slot":pair[0],"kind":pair[1]}))
	assert(p.human("worker") and p.human("ready"))
	var sent:=false;var planned:=-1;var rush_seen:=false
	for tick in range(30000):
		if m.finished:break
		if m.phase=="build" and b.wave>0 and planned!=b.wave:
			planned=b.wave
			if m.embers[0]>=110:sent=p.human("send",{"kind":"armor","gate":0}) or sent
			for slot in [14,16,18,20]:
				if b.seat_gold[0]>=100 and b.fighter_count(0)<b.ROSTER_CAP and b.fighter_in_slot(0,slot).is_empty():assert(p.human("recruit",{"slot":slot,"kind":"vanguard"}))
			p.advance(1.0/30.0);assert(p.human("ready"))
		p.advance(1.0/30.0)
		if b.enemies.any(func(e):return is_equal_approx(b.path_speed_multiplier(e),1.30)):rush_seen=true
	assert(rush_seen)
	assert(m.finished and b.wave==6 and m.score(b)[0]==6 and m.score(m.boards[1])[0]==6 and sent and b.ranged_impacts>0 and b.fighter_hits>0)
	assert(SiegeVanguardWire.frame(p.frame(),g) and SiegeVanguardWire.result(m.result,p.frame()) and m.result.arena_variant==variant)
	assert(p.record_saved and p.records.get_record("vanguard:1:obsidian-foundry").plays==1 and p.records.get_record("vanguard:1:emerald-stair").plays==0 and p.records.get_record("vanguard:1").plays==0 and p.records.get_record("vanguard:1:obsidian-foundry:veteran").plays==0)
	assert(SiegeVanguardDebrief.text(m.result,p.frame(),"offline").contains("OBSIDIAN FOUNDRY • 1v1 • OFFLINE AI") and SiegeVanguardDebrief.text(m.result,p.frame(),"offline").contains("UNRANKED • NO RP"))
	print("NATIVE_VANGUARD_FOUNDRY PASS identical 15x19 47-cell eight-turn actual six-wave 1v1 combat, paid recruits, earned Ember raid, separate record, rejected malformed geometry and no ranked queue")
	quit()
