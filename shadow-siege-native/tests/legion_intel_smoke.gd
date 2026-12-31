extends SceneTree
func _initialize()->void:call_deferred("run")
func settle()->void:
	for i in range(5):await process_frame
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for n in [1,4]:
		var m:=SiegeLegionMatch.new(data,"free",77,30,n)
		for wave in range(1,31):
			var rows:=SiegeLegionIntel.wave_rows(data,wave,n);var actual:Array=m.boards[0].map.waveQueues[wave-1]
			var sum:=0
			for row in rows:
				assert(actual.count(row.kind)==int(row.per_camp) and int(row.per_camp)==n*int(row.per_lane));sum+=int(row.per_camp)
			assert(sum==actual.size())
		var frame:=SiegeLegionProjection.snapshot(m,0)
		var text_value:=SiegeLegionIntel.text(data,frame,"stormshot",1)
		assert(text_value.contains("NEXT WAVE 1 / 30") and text_value.contains("Rival-purchased enemies are hidden") and text_value.contains("43 ATK"))
		# A malformed/fake opponent purchase is never used to build public forecast.
		var hidden:Array=[];hidden.resize(99);hidden.fill("warden");frame.camps[1]["secret_raids"]=hidden
		assert(SiegeLegionIntel.text(data,frame,"stormshot",1)==text_value)
	for kind in SiegeLegionDraft.POOL:
		for level in range(1,5):
			var stats:=SiegeLegionIntel.warrior(kind,level);var actual:=SiegeVanguardBoard.role_tier_stats(kind,level)
			for k in ["hp","damage","interval","range","block","shield","speed"]:assert(stats[k]==actual[k])
	var l:=SiegeLegionLobby.new();l.setup(data);root.add_child(l);l.size=Vector2(720,1280);await settle()
	l.mode_buttons.free.pressed.emit();l.start(23);l.set_process(false);await settle()
	assert(Rect2(Vector2.ZERO,l.size).encloses(l.intel_button.get_global_rect()))
	l.role_buttons.vanguard.pressed.emit();l.intel_button.pressed.emit();await settle()
	assert(l.intel_dialog.visible and (l.intel_dialog.dialog_text.contains("Vanguard") or l.intel_dialog.dialog_text.contains("VANGUARD")))
	assert(l.intel_dialog.dialog_text.contains("NEXT WAVE 1") and l.frame.gold==600 and l.frame.own_fighters.is_empty())
	assert(Rect2(Vector2.ZERO,l.size).encloses(l.intel_dialog.get_ok_button().get_global_rect()))
	l.request_back();assert(not l.intel_dialog.visible and l.frame.gold==600)
	l.queue_free();await settle()
	print("LEGION_INTEL PASS exact public 30-wave composition 1v1/4v4, authentic 12-role tier values, hidden raids excluded, native read-only modal/back")
	quit()
