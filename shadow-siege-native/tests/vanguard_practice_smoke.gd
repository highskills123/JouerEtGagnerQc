extends SceneTree
func _initialize()->void:call_deferred("run")
func play(data:Dictionary,n:int)->void:
	var p:=SiegeVanguardPractice.new(data,n);var m:=p.game;var b:=m.boards[0] as SiegeVanguardBoard
	for pair in [[6,"bulwark"],[8,"ranger"],[10,"arcanist"],[12,"vanguard"]]:
		assert(p.human("recruit",{"slot":pair[0],"kind":pair[1]}))
	assert(p.human("worker") and p.human("ready"))
	var first:=m.tick;p.set_paused(true);p.advance(.25);assert(m.tick==first);p.set_paused(false)
	var sent:=false;var planned:=-1
	for tick in range(30000):
		if m.finished:break
		if m.phase=="build" and b.wave>0 and planned!=b.wave:
			planned=b.wave
			if m.embers[0]>=110:sent=p.human("send",{"kind":"armor","gate":n-1}) or sent
			for slot in [14,16,18,20]:
				if slot in b.formation_slots(0) and b.fighter_in_slot(0,slot).is_empty() and b.seat_gold[0]>=100 and b.fighter_count(0)<b.ROSTER_CAP:p.human("recruit",{"slot":slot,"kind":"vanguard"})
			p.advance(1.0/30.0)
			for slot in [6,8]:
				var cost:=b.upgrade_price_fighter(0,slot)
				if cost>0 and b.seat_gold[0]>=cost:p.human("forge",{"slot":slot})
			assert(p.human("ready"))
		p.advance(1.0/30.0)
	assert(m.finished and sent and b.fighter_hits>0 and (m.boards[1] as SiegeVanguardBoard).fighter_hits>0)
	assert(m.send_receipts.any(func(receipt):return int(receipt.seat)>=n))
	assert(m.workers[n]>0 and m.income_paid[n]>0 and m.ember_earned[n]>0)
	assert(m.result.ruleset==m.VANGUARD_RULESET and m.result.team_size==n)
	print("VANGUARD_OFFLINE_REAL ",n," ",m.result," human sent ",sent," rival workers ",m.workers[n])
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for n in [1,2,4]:play(data,n)
	print("NATIVE_VANGUARD_PRACTICE PASS authentic AI allies/rivals with same economy and auto combat, actual 1v1 2v2 4v4 results")
	quit()
