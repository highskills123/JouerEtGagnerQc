extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for mode in [SiegeAbyssalLobby,SiegeCrownbreakerLobby]:
		var l:Control=mode.new();l.setup(data);root.add_child(l);l.size=Vector2(680,1200);await process_frame;l.start_battle();await process_frame
		var b:SiegeBattle=l.battle;var pad:Vector2i=l.recommended_cell();assert(pad.x>=0)
		l.select_cell(pad);l.build_button.pressed.emit();assert(not l.priority_button.disabled)
		var t:Dictionary=b.towers[0]
		assert(b.begin_wave());b.queue.clear();b.spawn("tempest");b.spawn("swift")
		var route:=b.path;var best:=0
		for i in range(route.size()-1):
			if Vector2(pad).distance_to(route[i])<float(b.guardian_range(t))-.8 and Vector2(pad).distance_to(route[i+1])<float(b.guardian_range(t))-.8:best=i;break
		b.enemies[0].progress=best;b.enemies[1].progress=best+.7
		l.refresh();assert(b.target_for(t).type=="swift")
		for i in range(5):l.priority_button.pressed.emit()
		assert(t.priority=="boss" and b.target_for(t).type=="tempest" and l.priority_button.text=="TGT BOSS")
		# Real model uses this preference on its actual archer attack.
		t.cooldown=0.0;var boss_id:int=b.enemies[0].id
		var actual_arrow:=false
		for i in range(60):
			b.step(.025)
			if b.arrows.any(func(arrow):return arrow.enemy_id==boss_id):actual_arrow=true;break
		assert(actual_arrow)
		l.queue_free();await process_frame
	print("NATIVE_CUSTOM_PRIORITY PASS paid actual tower changes from advanced escort to real boss via native target button in both modes")
	quit()
