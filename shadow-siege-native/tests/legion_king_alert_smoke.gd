extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var l:=SiegeLegionLobby.new();l.setup(data);root.add_child(l);l.size=Vector2(720,1280)
	for i in range(5):await process_frame
	l.size_buttons[1].pressed.emit();l.start(55);l.set_process(false)
	for i in range(5):await process_frame
	var m:=l.practice.game;var b:=m.boards[0] as SiegeLegionBoard
	assert(l.arena.king_threats[0].attackers==0 and l.king_status_buttons[0].text.contains("320/320"))
	var initial_king:Dictionary=l.minimap.marker_rows().filter(func(r):return r.kind=="king" and r.side==0)[0]
	assert(initial_king.approaching==0 and initial_king.attackers==0)
	assert(l.practice.human("ready") and m.submit(1,{"op":"ready","seq":0}).ok)
	var approach:=false;var attack:=false;var strike:=false;var damaged:=false
	for i in range(12000):
		m.advance_tick()
		var f:=SiegeLegionProjection.snapshot(m,0);var rows:=SiegeLegionKingThreat.rows(f,l.arena.camp_geometry)
		if rows[0].approaching>0 and not approach:
			l.refresh()
			var king:Dictionary=l.minimap.marker_rows().filter(func(r):return r.kind=="king" and r.side==0)[0]
			assert(king.approaching==rows[0].approaching and king.attackers==rows[0].attackers)
			approach=true
		if rows[0].attackers>0 and not attack:
			l.refresh()
			var king:Dictionary=l.minimap.marker_rows().filter(func(r):return r.kind=="king" and r.side==0)[0]
			assert(king.attackers==rows[0].attackers and king.approaching==rows[0].approaching)
			attack=true
		if b.king_attacks>0 and b.attack_fx.any(func(fx):return fx.kind=="legion_king_strike"):strike=true
		if b.king_damage_taken>0 and b.attack_fx.any(func(fx):return fx.kind=="legion_king_hit"):damaged=true
		if approach and attack and strike and damaged and rows[0].attackers>0:break
	assert(approach and attack and strike and damaged)
	l.refresh()
	assert(l.king_status_buttons[0].text.contains("ATTACK") and int(l.arena.king_threats[0].hp)<320)
	for king in l.minimap.marker_rows().filter(func(r):return r.kind=="king"):
		var actual:Dictionary=l.arena.king_threats[int(king.side)]
		assert(king.hp==actual.hp and king.attackers==actual.attackers and king.approaching==actual.approaching)
	var gold:int=int(l.frame.gold)
	l.king_status_buttons[0].pressed.emit()
	for i in range(3):await process_frame
	assert(l.arena.focus.y>15 and l.arena.zoom_index==2 and l.selected_pad==-1 and int(l.frame.gold)==gold)
	l.king_status_buttons[1].pressed.emit()
	for i in range(3):await process_frame
	assert(l.arena.focus.x>15 and int(l.frame.gold)==gold)
	print("LEGION_KING_ALERT PASS real approaching attackers and King strike/received damage, truthful alert and matching live minimap counts, two camera buttons with no spend")
	l.queue_free();await process_frame;quit()
