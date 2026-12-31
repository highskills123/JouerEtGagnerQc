extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var p:=SiegeLegionPractice.new(data,"random",6,812);var m:=p.game;var b:=m.boards[0] as SiegeLegionBoard;var mirror:=m.boards[1] as SiegeLegionBoard
	var g:=SiegeLegionProjection.geometry(m)
	assert(g.combined==[57,36] and g.squares.size()==4 and g.pads.size()==4 and g.routes[0].size()==60 and g.rounds==6)
	var pick:=b.choices_for(0)
	var front:String=pick.filter(func(k):return k in SiegeLegionDraft.FRONTLINE)[0]
	var ranged:String=pick.filter(func(k):return k in SiegeLegionDraft.RANGED)[0]
	assert(p.human("recruit",{"slot":10,"kind":front}) and p.human("recruit",{"slot":20,"kind":ranged}))
	var cheapest:=pick[0]
	for k in pick:
		if SiegeVanguardBoard.role_spec(k).cost<SiegeVanguardBoard.role_spec(cheapest).cost:cheapest=k
	for pad in [30,40]:
		if b.seat_gold[0]>=int(SiegeVanguardBoard.role_spec(cheapest).cost)+60:assert(p.human("recruit",{"slot":pad,"kind":cheapest}))
	assert(p.human("worker"))
	for i in range(120):p.advance(1.0/30.0)
	var f:=p.frame();assert(f.camps.size()==2 and f.choices==pick and f.own_fighters.size()>=3)
	assert(f.camps[1].fighters.size()>0 and f.camps[0].fighters.size()>f.own_fighters.size())
	for camp in f.camps:
		assert(not camp.has("gold") and not camp.has("lumber") and not camp.has("choices") and not camp.has("raid") and not camp.has("tower_wars"))
		for actor in camp.fighters:
			assert(not actor.has("forge_cost") and not actor.has("refund"))
	for actor in f.own_fighters:
		assert(actor.has_all(["pad","refund","forge_cost"]) and Vector2(int(actor.at[0]),int(actor.at[1]))==Vector2(b.cell_for_slot(0,int(actor.pad))))
	var observed=mirror.fighters[0];var previous:=Vector2(observed.home,observed.progress)
	f.camps[1].fighters[0].hp=0
	assert(mirror.fighters[0].hp>0)
	assert(p.human("ready"))
	for tick in range(1000):
		p.advance(1.0/30.0)
		if m.phase=="wave":break
	assert(m.phase=="wave")
	var fighter:=b.fighter_in_slot(0,10)
	assert(b.fighter_deploying(fighter) and b.fighter_position(fighter)==Vector2(b.cell_for_slot(0,10)))
	var start:=b.fighter_position(fighter)
	p.advance(1.0/30.0)
	assert(b.fighter_position(fighter)!=start and b.fighter_deploying(fighter) and b.fighter_hits==0)
	var projected:=p.frame()
	assert(projected.camps[0].fighters[0].deploying and projected.camps[0].fighters[0].mode=="walk")
	var planned:=0;var sent:=false
	for tick in range(30000):
		if m.finished:break
		if m.phase=="build" and b.wave>planned:
			planned=b.wave
			if m.embers[0]>=110:
				var before:=m.embers[0]
				var accepted:=p.human("send",{"kind":"armor","gate":3})
				if accepted:
					var receipt:Dictionary=p.human_response.receipt
					assert(SiegeLegionWire.raid_receipt(receipt,4,0,6) and receipt.lumber_before==before and receipt.lumber_after==m.embers[0])
					var forged:=receipt.duplicate();forged.lumber_after+=1;assert(not SiegeLegionWire.raid_receipt(forged,4,0,6))
					sent=true
			var next:=b.choices_for(0);cheapest=next[0]
			for kind in next:
				if SiegeVanguardBoard.role_spec(kind).cost<SiegeVanguardBoard.role_spec(cheapest).cost:cheapest=kind
			for pad in [45,55,60,65]:
				if b.fighter_count(0)<8 and b.seat_gold[0]>=int(SiegeVanguardBoard.role_spec(cheapest).cost) and b.fighter_in_slot(0,pad).is_empty():assert(p.human("recruit",{"slot":pad,"kind":cheapest}))
			assert(p.human("ready"))
		p.advance(1.0/30.0)
	assert(m.finished and sent and b.wave==6 and mirror.wave==6 and m.result.draft_policy=="random")
	assert(m.result.fighter_hits[0]>0 and m.result.fighter_hits[1]>0)
	assert(p.record_saved and p.records.get_record("legion:random:6").plays==1 and p.records.get_record("legion:random:30").plays==0 and p.records.get_record("legion:free:6").plays==0)
	print("LEGION_DEPLOYMENT_PROJECTION PASS genuine 8-seat human vs AI, visible two camps with all actual pad builds, hidden private resources, real walking deployment before combat, earned target send and actual terminal six-round match ",m.result)
	quit()
