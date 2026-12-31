extends SceneTree
func _initialize()->void:call_deferred("run")
func command(m:SiegeVanguardMatch,seat:int,op:String,args:Dictionary={})->Dictionary:
	var packet:Dictionary={"seq":m.next_seq[seat],"op":op};packet.merge(args);return m.submit(seat,packet)
func play(data:Dictionary,n:int)->void:
	var m:=SiegeVanguardMatch.new(data,n)
	assert(m.team_size==n and m.next_seq.size()==n*2 and m.boards.size()==2)
	assert(not m.submit(-1,{"seq":0,"op":"ready"}).ok)
	assert(not command(m,0,"place",{"x":0,"y":0,"kind":"spirit"}).ok)
	assert(not command(m,0,"recruit",{"slot":6,"kind":"vanguard","gold":99999}).ok)
	assert(m.next_seq[0]==0)
	for seat in range(n*2):
		var board:=m.boards[m.team_of(seat)] as SiegeVanguardBoard;var local:=seat%n
		for pair in [[6,"bulwark"],[8,"ranger"],[10,"arcanist"],[12,"vanguard"]]:
			assert(command(m,seat,"recruit",{"slot":pair[0],"kind":pair[1]}).ok)
		assert(board.seat_gold[local]==75 and m.embers[seat]==0)
		assert(command(m,seat,"worker").ok and board.seat_gold[local]==15 and m.workers[seat]==1 and m.ember_rate(seat)==110)
		assert(command(m,seat,"ready").ok)
		assert(not command(m,seat,"recruit",{"slot":15,"kind":"vanguard"}).ok)
	m.advance_tick();assert(m.phase=="wave")
	assert(not command(m,0,"worker").ok and not m.buy_worker(0) and m.workers[0]==1)
	var first_ticks:=0
	while m.phase=="wave" and not m.finished and first_ticks<20000:
		m.advance_tick();first_ticks+=1
	assert(not m.finished and m.phase=="build")
	var a:=m.boards[0] as SiegeVanguardBoard;var b:=m.boards[1] as SiegeVanguardBoard
	assert(a.wave==1 and b.wave==1 and a.lives==a.max_lives and b.lives==b.max_lives)
	assert(a.fighter_hits>0 and b.fighter_hits>0 and a.fighter_distance>0 and b.fighter_distance>0)
	# Genuine paid rival dispatch after first cleared wave. It adds exactly
	# one foe to the opponent's chosen lane, not to the buyer's board.
	var old_a:int=a.seat_gold[0];var old_b:int=b.seat_gold[0];var prior:int=b.map.waveQueues[1].size()
	assert(m.embers[0]==110 and m.embers[n]==110 and m.ember_earned[0]==110)
	var receipt:=command(m,0,"send",{"kind":"armor","gate":n-1})
	assert(receipt.ok and receipt.receipt.cost==110 and a.seat_gold[0]==old_a and m.embers[0]==0 and m.embers[n]==110 and b.seat_gold[0]==old_b and b.map.waveQueues[1].size()==prior+1)
	assert(b.planned_lane(prior,2)==n-1 and m.income_rates[0]==16 and m.income_rates[n]==0)
	assert(not command(m,0,"send",{"kind":"scout","gate":0}).ok and m.embers[0]==0 and b.map.waveQueues[1].size()==prior+1)
	var private_view:=m.wars_view(n)
	assert(private_view.ruleset==m.VANGUARD_RULESET and private_view.incoming[n-1]==1 and private_view.last.is_empty() and private_view.send_currency=="ember" and private_view.embers==110 and private_view.workers==1 and private_view.worker_cost==85)
	assert(m.wars_view(0).last.kind=="armor" and m.wars_view(0).outgoing[n-1]==1)
	var sent_seen:=false;var rounds:=0;var income_after_two:=0
	while not m.finished and rounds<7:
		rounds+=1
		for seat in range(n*2):
			var board:=m.boards[m.team_of(seat)] as SiegeVanguardBoard;var local:=seat%n
			# Real paid recruits and/or upgrades. Cap commands per tick.
			for slot in [14,16,18,20]:
				if board.seat_gold[local]>=100 and board.fighter_in_slot(local,slot).is_empty() and slot in board.formation_slots(local) and board.fighter_count(local)<board.ROSTER_CAP:
					assert(command(m,seat,"recruit",{"slot":slot,"kind":"vanguard"}).ok)
			for slot in [6,8]:
				var cost:=board.upgrade_price_fighter(local,slot)
				if cost>0 and board.seat_gold[local]>=cost:command(m,seat,"forge",{"slot":slot})
			# A new tick between preparation commands keeps legitimate action rate bounded.
		m.advance_tick()
		for seat in range(n*2):assert(command(m,seat,"ready").ok)
		m.advance_tick()
		for tick in range(25000):
			for e in b.enemies:
				if e.get("tower_wars_sent",false):sent_seen=true;assert(int(e.lane)==n-1 and e.type=="armor")
			m.advance_tick()
			if m.phase!="wave":break
		if a.wave==2 and m.phase=="build":
			income_after_two=m.income_paid[0];assert(income_after_two==16 and m.income_paid[n]==0 and m.embers[0]==110 and m.embers[n]==220)
		print("VANGUARD_MATCH_REAL ",n," wave ",a.wave," / ",b.wave," shrine ",a.lives," / ",b.lives," phase ",m.phase)
	assert(m.finished and m.result.ruleset==m.VANGUARD_RULESET and m.result.team_size==n and m.result.winner in [-1,0,1] and sent_seen and income_after_two==16)
	assert(m.result.fighter_hits[0]>0 and m.result.fighter_hits[1]>0)
	# The exact genuine paid raid changes the rival KO count. Prestige
	# must follow the authoritative combat-time decision, not raw kills.
	assert(m.result.reason=="combat_time" and m.result.team_scores[0][0]==6 and m.result.team_scores[1][0]==6)
	assert(m.result.team_scores[0][1]==m.result.team_scores[1][1] and m.result.team_scores[0][2]!=m.result.team_scores[1][2])
	assert(m.result.winner==(0 if m.result.team_combat_ticks[0]<m.result.team_combat_ticks[1] else 1))
	var identity:=SiegeRankedLadder.new("user://real-tiebreak-identities-%d.json"%n)
	var accounts:Array=[]
	for i in range(n*2):accounts.append(identity.register("Real Tiebreak %d"%i).id)
	var ranking:=SiegeVanguardLadder.new(identity,"user://real-tiebreak-ranking-%d.json"%n)
	var key:="%032x"%n
	var changes:=ranking.record_match(key,accounts,m)
	assert(changes.size()==n*2 and ranking.ledger.size()==1)
	for i in range(n*2):
		var own_side:=0 if i<n else 1
		assert(changes[i]==(16 if m.winner==own_side else -16))
	var saved:=SiegeVanguardLadder.new(identity,ranking.path)
	assert(saved.healthy and saved.modes==ranking.modes and saved.personal_history(n,accounts[0])[0].own_score==m.result.team_scores[0].map(func(value):return int(value)))
	# Actual terminal wire consistency and shareable text for both perspectives.
	for side in [0,1]:
		var terminal:=SiegeVanguardProjection.snapshot(m,side*n)
		assert(SiegeVanguardWire.result(m.result,terminal))
		assert(SiegeVanguardWire.result(JSON.parse_string(JSON.stringify(m.result)),JSON.parse_string(JSON.stringify(terminal))))
		var rank_receipt={"recorded":true,"delta":changes[side*n],"profile":ranking.profile(n,accounts[side*n])}
		var summary:=SiegeVanguardDebrief.text(m.result,terminal,"ranked",rank_receipt)
		assert(summary.contains("CLEAR TIME DECIDED") and summary.contains("%+d RP"%changes[side*n]) and summary.contains("Raids %d / %d"%[int(m.result.team_sent[side]),int(m.result.team_sent[1-side])]))
		assert(not summary.contains(accounts[side*n]) and not summary.contains("Real Tiebreak"))
		assert(SiegeVanguardDebrief.text(m.result,terminal,"private",rank_receipt).contains("UNRANKED • NO RP"))
		assert(SiegeVanguardDebrief.text(m.result,terminal,"ranked").contains("RANKING NOT RECORDED"))
		var wrong:=m.result.duplicate(true);wrong.team_combat_ticks[side]+=1
		assert(not SiegeVanguardWire.result(wrong,terminal) and SiegeVanguardDebrief.text(wrong,terminal,"private").is_empty())
		wrong=m.result.duplicate(true);wrong.team_scores[side][2]+=1
		assert(not SiegeVanguardWire.result(wrong,terminal))
		wrong=m.result.duplicate(true);wrong.team_sent[side]+=1
		assert(not SiegeVanguardWire.result(wrong,terminal))
		wrong=m.result.duplicate(true);wrong.fighter_deaths[side]=1000001
		assert(not SiegeVanguardWire.result(wrong,terminal))
	var altered:Dictionary=ranking.ledger[0].duplicate(true);altered.winner=1-m.winner
	assert(not ranking.valid_entry(altered))
	print("VANGUARD_REAL_RANKED_TIEBREAK ",n," unequal KOs, actual time, durable RP ",changes)
	print("VANGUARD_COMPLETED ",n," ",m.result)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"));var prior:=JSON.stringify(data)
	for n in [1,2,4]:play(data,n)
	assert(JSON.stringify(data)==prior)
	print("NATIVE_VANGUARD_MATCH PASS true 1v1/2v2/4v4 automatic combat, exact earned ember rival send, worker purchase and earned income, authority/formation guards and real result")
	quit()
