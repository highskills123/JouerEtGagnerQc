extends SceneTree
func _initialize()->void:call_deferred("run")
func clash(data:Dictionary,n:int,variant:String,veteran_side:int)->Dictionary:
	var p:=SiegeVanguardPractice.new(data,n,variant,"veteran")
	var m:=p.game
	# Both squads use actual legal AI action functions, no inflated HP,
	# injected score or new resources. Only the decision policy differs.
	var prior:=-1
	var veteran_casts:=0
	for tick in range(SiegeVanguardMatch.VANGUARD_TICKS+1):
		if m.finished:break
		if m.phase=="build":
			if prior!=m.boards[0].wave:prior=m.boards[0].wave;p.ai_actions.clear()
			for seat in range(n*2):
				if m.ready.has(seat) or (m.tick+seat)%p.AI_INTERVAL!=0:continue
				p.difficulty="veteran" if m.team_of(seat)==veteran_side else "standard"
				p.ai_act(seat)
		m.advance_tick()
	assert(m.finished and m.result.reason in ["battle_complete","combat_time"])
	var veteran:=m.boards[veteran_side] as SiegeVanguardBoard
	assert(veteran.fighters.size()>0)
	assert(m.workers[veteran_side*n]>=1 and m.ember_earned[veteran_side*n]>0)
	var sent:=int(m.result.team_sent[veteran_side])
	print("VETERAN REAL ",n," ",variant," side ",veteran_side," winner ",m.winner," sends ",m.result.team_sent," waves/shrine ",m.result.team_scores," combat ",m.result.team_combat_ticks," heals ",veteran.healing_casts)
	return {"winner":m.winner,"veteran":veteran_side,"game":m,"practice":p,"sent":sent}
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var results:Array=[]
	for side in [0,1]:
		results.append(clash(data,1,"classic",side))
		results.append(clash(data,1,SiegeVanguardBoard.PORTRAIT_DUEL,side))
	results.append(clash(data,2,"classic",0))
	results.append(clash(data,4,"classic",1))
	var wins:=0
	for row in results:
		if row.winner==row.veteran:wins+=1
	print("VETERAN BENCH ",wins," / ",results.size())
	assert(wins>=4)
	# Real completed offline results record separately without altering standard.
	var practice:SiegeVanguardPractice=results[0].practice
	practice.difficulty="veteran";practice.records=SiegeCustomRecords.new("user://vg-veteran-records.json")
	assert(practice.records.record_vanguard(practice))
	assert(practice.records.get_record("vanguard:1:veteran").plays==1 and practice.records.get_record("vanguard:1").plays==0)
	var classic:SiegeVanguardPractice=results[2].practice
	classic.difficulty="standard";classic.records=practice.records
	assert(classic.records.record_vanguard(classic))
	assert(practice.records.get_record("vanguard:1:veteran").plays==1 and practice.records.get_record("vanguard:1").plays==1)
	assert(SiegeCustomRecords.new("user://vg-veteran-records.json").get_record("vanguard:1:veteran").plays==1)
	print("VANGUARD VETERAN PASS real legal AI pressure, distinct offline records, no free resources")
	quit()
