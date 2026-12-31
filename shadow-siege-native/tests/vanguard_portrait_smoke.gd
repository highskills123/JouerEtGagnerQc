extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var p:=SiegeVanguardPractice.new(data,1,SiegeVanguardBoard.PORTRAIT_DUEL);var m:=p.game;var b:=m.boards[0] as SiegeVanguardBoard
	assert(b.extent==Vector2i(13,17) and b.shrine==Vector2i(6,16) and b.routes[0].size()==33 and b.routes[0][0]==Vector2(6,0))
	var classic:=SiegeVanguardMatch.new(data,1);assert(classic.boards[0].extent==Vector2i(21,13) and not SiegeVanguardProjection.geometry(classic.boards[0]).has("arena_variant"))
	assert(m.boards[1].routes==b.routes and b.formation_slots(0).size()==27)
	for i in range(b.routes[0].size()-1):assert(b.routes[0][i].distance_to(b.routes[0][i+1])==1.0)
	var g:=SiegeVanguardProjection.geometry(b);assert(SiegeVanguardWire.geometry(g))
	var bad:=g.duplicate(true);bad.arena_variant="classic";assert(not SiegeVanguardWire.geometry(bad))
	bad=g.duplicate(true);bad.routes[0][7]=[9,9];assert(not SiegeVanguardWire.geometry(bad))
	var f:=p.frame();assert(SiegeVanguardWire.frame(f,g));f.arena_variant="classic";assert(not SiegeVanguardWire.frame(f,g))
	for pair in [[6,"bulwark"],[8,"ranger"],[10,"arcanist"],[12,"vanguard"]]:assert(p.human("recruit",{"slot":pair[0],"kind":pair[1]}))
	assert(p.human("worker") and p.human("ready"))
	var sent:=false;var planned:=-1
	for tick in range(30000):
		if m.finished:break
		if m.phase=="build" and b.wave>0 and planned!=b.wave:
			planned=b.wave
			if m.embers[0]>=110:sent=p.human("send",{"kind":"armor","gate":0}) or sent
			for slot in [14,16,18,20]:
				if b.seat_gold[0]>=100 and b.fighter_count(0)<b.ROSTER_CAP and b.fighter_in_slot(0,slot).is_empty():assert(p.human("recruit",{"slot":slot,"kind":"vanguard"}))
			p.advance(1.0/30.0);assert(p.human("ready"))
		p.advance(1.0/30.0)
	assert(m.finished and b.wave==6 and m.score(b)[0]==6 and m.score(m.boards[1])[0]==6 and sent and b.ranged_impacts>0 and b.fighter_hits>0)
	assert(SiegeVanguardWire.frame(p.frame(),g) and SiegeVanguardWire.result(m.result,p.frame()))
	assert(m.result.arena_variant==SiegeVanguardBoard.PORTRAIT_DUEL and p.record_saved)
	assert(p.records.get_record("vanguard:1:emerald-stair").plays==1 and p.records.get_record("vanguard:1").plays==0)
	print("NATIVE_VANGUARD_PORTRAIT PASS exact 13x17 continuous 33-cell distinct portrait duel, actual six waves, earn/send and separate personal record ",m.result)
	quit()
