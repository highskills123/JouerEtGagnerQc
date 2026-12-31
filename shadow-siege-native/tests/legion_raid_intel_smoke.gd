extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var p:=SiegeLegionPractice.new(data,"free",6,123,1);var m:=p.game
	var f:=p.frame();var rows:=SiegeLegionIntel.raid_rows(data,f)
	assert(rows.size()==7)
	for r in rows:
		assert(int(r.cost)==int(SiegeTowerWarsMatch.PRICES[r.kind]) and int(r.unlock)==int(SiegeTowerWarsMatch.UNLOCK_WAVE[r.kind]) and int(r.income_gain)==int(SiegeWarEconomyMatch.INCOME_STEP[r.kind]) and not r.available)
	for pair in [[10,"bulwark"],[20,"ranger"],[30,"arcanist"],[40,"vanguard"]]:assert(p.human("recruit",{"slot":pair[0],"kind":pair[1]}))
	assert(p.human("worker") and p.human("ready"))
	for i in range(18000):
		p.advance(1.0/30.0)
		if m.phase=="build" and m.boards[0].wave==1 and m.embers[0]>=110:break
	assert(m.phase=="build" and m.embers[0]>=110)
	f=p.frame();var armor:Dictionary=SiegeLegionIntel.raid_rows(data,f).filter(func(r):return r.kind=="armor")[0]
	assert(armor.available and int(armor.income_gain)==16)
	var before:=int(f.income);assert(p.human("send",{"kind":"armor","gate":0}));assert(m.income_rates[0]==before+int(armor.income_gain))
	var receipt:Dictionary=p.human_response.receipt;assert(SiegeLegionWire.raid_receipt(receipt,1,0,6))
	var guide:=SiegeLegionIntel.raid_text(data,p.frame(),0)
	assert(guide.contains("YOUR LAST SEND: Armor") and guide.contains("110 L") and guide.contains("TARGET: RIVAL 1"))
	f=p.frame().duplicate(true);f.income=59
	assert(SiegeLegionIntel.raid_rows(data,f).all(func(r):return r.income_gain==1))
	# Real modal toggle, exact readable action state with no spend.
	var l:=SiegeLegionLobby.new();l.setup(data);root.add_child(l);l.size=Vector2(720,1280)
	for i in range(4):await process_frame
	l.start(23);l.set_process(false)
	for i in range(4):await process_frame
	l.intel_button.pressed.emit();await process_frame;l.intel_toggle.pressed.emit();await process_frame
	assert(l.intel_dialog.visible and l.intel_dialog.dialog_text.contains("TARGET: RIVAL 1") and l.intel_dialog.heading.text.contains("RAID GUIDE") and l.frame.gold==600)
	l.intel_toggle.pressed.emit();assert(l.intel_dialog.dialog_text.contains("NEXT WAVE 1"))
	assert(l.intel_dialog.cancel_key(true) and l.intel_dialog.visible)
	l.request_back();assert(not l.intel_dialog.visible and l.frame.gold==600)
	assert(not l.intel_dialog.cancel_key(true))
	l.queue_free();await process_frame
	print("LEGION_RAID_INTEL PASS actual seven costs/unlocks/capped income, exact earned/paid raid and last receipt, real read-only guide toggle")
	quit()
