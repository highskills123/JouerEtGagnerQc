extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	# All twelve roles and all tiers: summary matches the actual paid gold
	# and actual sell refund, including upgraded fighters, no guessed score.
	for kind in SiegeLegionDraft.POOL:
		var m:=SiegeLegionMatch.new(data,"free",18,30,1)
		var b:=m.boards[0] as SiegeLegionBoard
		b.seat_gold[0]=10000 # isolated source fixture; no APK or user data
		var gold:=int(b.seat_gold[0])
		assert(b.recruit(0,10,kind))
		for level in range(1,5):
			var f:=SiegeLegionProjection.snapshot(m,0)
			var row:=SiegeLegionIntel.army(f)
			assert(row.value==gold-int(b.seat_gold[0]) and row.value==int(b.fighter_in_slot(0,10).spent))
			assert(row.count==1 and row.front+row.ranged+row.support==1 and row.refund==floori(float(row.value)*.60))
			assert(SiegeLegionIntel.army(SiegeLegionProjection.snapshot(m,1)).value==0)
			if level<4:assert(b.upgrade_fighter(0,10))
		var refund:=int(SiegeLegionIntel.army(SiegeLegionProjection.snapshot(m,0)).refund);var before:=int(b.seat_gold[0])
		assert(b.sell_fighter(0,10) and int(b.seat_gold[0])==before+refund)
		assert(SiegeLegionIntel.army(SiegeLegionProjection.snapshot(m,0)).count==0)
	var l:=SiegeLegionLobby.new();l.setup(data);root.add_child(l);l.size=Vector2(720,1280)
	for i in range(4):await process_frame
	l.mode_buttons.free.pressed.emit();l.start(18);l.set_process(false)
	for i in range(4):await process_frame
	l.select_pad(Vector2i(l.arena.world_pad(10)));l.role_buttons.ranger.pressed.emit();l.build_button.pressed.emit()
	assert(l.frame.gold==475 and l.economy.text.contains("Army 125G · 1/8"))
	l.forge_button.pressed.emit();assert(l.frame.gold==325 and l.economy.text.contains("Army 275G · 1/8"))
	l.worker_button.pressed.emit();assert(l.frame.gold==265 and l.economy.text.contains("Army 275G · 1/8") and l.economy.text.contains("Workers 1 · +5L/s"))
	l.intel_button.pressed.emit();await process_frame
	assert(l.intel_dialog.dialog_text.contains("275 G INVESTED") and l.intel_dialog.dialog_text.contains("0 frontline • 1 ranged • 0 support") and l.intel_dialog.dialog_text.contains("165 G"))
	l.request_back();l.sell_button.pressed.emit();assert(l.frame.gold==430 and l.economy.text.contains("Army 0G · 0/8"))
	l.queue_free();await process_frame
	print("LEGION_ARMY_VALUE PASS exact all 12 roles and four tiers gold paid/refund and genuine recruit, forge, worker, sell onscreen independent of enemy wallet")
	quit()
