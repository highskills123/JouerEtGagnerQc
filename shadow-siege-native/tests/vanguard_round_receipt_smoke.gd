extends SceneTree
func _initialize()->void:call_deferred("run")
func action(m:SiegeVanguardMatch,seat:int,op:String,args:Dictionary={})->Dictionary:
	var p:Dictionary={"op":op,"seq":m.next_seq[seat]};p.merge(args);return m.submit(seat,p)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"));var m:=SiegeVanguardMatch.new(data,1);var b:=m.boards[0] as SiegeVanguardBoard
	for seat in range(2):
		for pair in [[6,"bulwark"],[8,"ranger"],[10,"arcanist"],[12,"vanguard"]]:assert(action(m,seat,"recruit",{"slot":pair[0],"kind":pair[1]}).ok)
		assert(action(m,seat,"worker").ok and action(m,seat,"ready").ok)
	m.advance_tick();assert(m.phase=="wave" and not SiegeVanguardProjection.snapshot(m,0).has("round_recap"))
	var start:int=b.seat_gold[0]
	for i in range(10000):
		m.advance_tick()
		if m.phase=="build":break
	assert(m.phase=="build" and b.wave==1)
	var f:=SiegeVanguardProjection.snapshot(m,0);var r:Dictionary=f.round_recap
	assert(r.wave==1 and r.gold_earned==b.seat_gold[0]-start and r.income_earned==0 and r.embers_earned==110 and r.team_kills==4 and r.shrine_lost==0 and r.fighters_total==4)
	assert(SiegeVanguardWire.frame(f,SiegeVanguardProjection.geometry(b)))
	f.round_recap.embers_earned=9999;assert(not SiegeVanguardWire.frame(f,SiegeVanguardProjection.geometry(b)) and m.round_receipts[0].embers_earned==110)
	for i in range(20):m.advance_tick()
	assert(m.round_receipts[0]==r or m.round_receipts[0].embers_earned==110)
	var guide:=SiegeVanguardRaidGuide.rows(SiegeVanguardProjection.snapshot(m,0),data)
	assert(guide.size()==7)
	var armor:Dictionary=guide.filter(func(row):return row.kind=="armor")[0]
	var healer:Dictionary=guide.filter(func(row):return row.kind=="healer")[0]
	assert(armor.status=="READY" and armor.ember_after==0 and armor.income_gain==16 and armor.income_after==16 and healer.status=="UNLOCK W3")
	assert(m.embers[0]==110 and m.income_rates[0]==0 and m.send_receipts.is_empty())
	assert(action(m,0,"send",{"kind":"armor","gate":0}).ok)
	assert(m.embers[0]==armor.ember_after and m.income_rates[0]==armor.income_after)
	var next_guide:=SiegeVanguardRaidGuide.rows(SiegeVanguardProjection.snapshot(m,0),data)
	assert(next_guide.filter(func(row):return row.kind=="armor")[0].status=="NEED 110 E")
	for seat in range(2):assert(action(m,seat,"ready").ok)
	m.advance_tick();start=b.seat_gold[0]
	for i in range(10000):
		m.advance_tick()
		if m.phase=="build":break
	assert(m.phase=="build" and b.wave==2)
	var second:Dictionary=SiegeVanguardProjection.snapshot(m,0).round_recap
	assert(second.wave==2 and second.gold_earned==b.seat_gold[0]-start and second.income_earned==16 and second.embers_earned==110 and m.embers[0]==110)
	assert(SiegeVanguardProjection.snapshot(m,1).round_recap.income_earned==0)
	print("NATIVE_VANGUARD_ROUND_RECEIPT PASS actual two cleared-wave own gold/Ember, investment income, shared KOs and living formation; no repeated award or rival wallet")
	quit()
