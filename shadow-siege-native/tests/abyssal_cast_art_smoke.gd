extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for kind in SiegeTimedGuardianBattle.TIMED_GUARDIANS:
		var l:=SiegeAbyssalLobby.new();l.setup(data);root.add_child(l);l.size=Vector2(720,1280);await process_frame
		l.play_button.pressed.emit();await process_frame;await process_frame
		var b:=l.battle;var a:=l.arena.actors as SiegeRuneDraftActors
		assert(l.roster_buttons.has(kind) and a.diagnostic_prefix=="ABYSSAL")
		l.roster_buttons[kind].pressed.emit()
		var p:=Vector2i(7,5);var touch:=InputEventScreenTouch.new();touch.index=0;touch.position=l.arena.point(Vector2(p));touch.pressed=true;l.arena._gui_input(touch);touch.pressed=false;l.arena._gui_input(touch)
		assert(not l.build_button.disabled);var old:=b.gold;l.build_button.pressed.emit();assert(b.gold==old-int(data.towers[kind].cost))
		for pose in range(4):assert(a.textures.has("draft-%s-cast-%d"%[kind,pose]))
		l.wave_button.pressed.emit();assert(b.phase=="wave")
		var seen:Dictionary={};var hit:=false
		for i in range(3000):
			l.advance(1.0/30.0)
			var row:Dictionary=l.arena.state.towers[0];var pose:=int(row.pose);seen[pose]=true
			assert(a.guardian_texture(row).resource_path.ends_with("draft-%s-cast-%d.webp"%[kind,pose]))
			for fx in l.arena.state.effects:
				if fx.kind=="draft_"+kind+"_impact":hit=true
			if seen.size()==4 and hit:break
		assert(seen.size()==4 and hit)
		print("ABYSSAL GENUINE CAST ",kind," paid first-wave guardian, four exact art states and true hit effect")
		l.queue_free();await process_frame
	print("NATIVE_ABYSSAL_CAST_ART PASS eight additional original animated guardians shared with Rune Draft, true paid native touches and actual contacts")
	quit()
