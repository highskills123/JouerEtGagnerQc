extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for players in [1,4]:
		var m:=SiegeLegionMatch.new(data,"free",18,6,players)
		var g:=SiegeLegionProjection.geometry(m)
		var a:=SiegeLegionArena.new();root.add_child(a);a.size=Vector2(700,720);assert(a.setup_legion(g))
		for side in range(2):
			for lane in range(players):
				var seat:int=side*int(players)+lane
				var f:=SiegeLegionProjection.snapshot(m,seat);assert(a.apply_legion(f))
				var b:=m.boards[side] as SiegeLegionBoard
				for slot in range(b.owned_pads[lane].size()):
					var r:=a.preview_for(slot,"ranger")
					assert(r.home==b.home_indices[lane][slot] and r.pad_at==a.world_pad(slot))
					assert(r.rally_at==a.overview_cell(side,b.routes[lane][r.home]))
					assert(is_equal_approx(float(r.reach),float(b.fighter_stats("ranger",1).range)))
					assert(r.route_reach.size()>=2 and a.owned_pad_at(Vector2i(r.pad_at))==slot)
				assert(a.preview_for(-1,"ranger").is_empty() and a.preview_for(10,"bad").is_empty())
				var before:=int(f.gold);a.set_pad(10);a.set_formation_preview(10,"ranger")
				assert(a.formation_preview.kind=="ranger" and m.boards[side].seat_gold[lane]==before)
				assert(m.submit(seat,{"op":"recruit","seq":m.next_seq[seat],"slot":10,"kind":"ranger"}).ok)
				assert(b.fighter_in_slot(lane,10).home==a.formation_preview.home and b.seat_gold[lane]==before-125)
				a.set_pad(-1);assert(a.formation_preview.is_empty())
		a.queue_free();await process_frame
	var l:=SiegeLegionLobby.new();l.setup(data);root.add_child(l);l.size=Vector2(720,1280)
	for i in range(4):await process_frame
	l.mode_buttons.free.pressed.emit();l.start(18);l.set_process(false)
	for i in range(4):await process_frame
	l.select_pad(Vector2i(l.arena.world_pad(10)));l.role_buttons.ranger.pressed.emit();await process_frame
	assert(l.arena.formation_preview.kind=="ranger" and l.selection.text.contains("Rally") and l.frame.gold==600)
	l.focus_camp_card(1,0);assert(l.arena.formation_preview.is_empty() and l.selected_pad==-1 and l.frame.gold==600)
	l.my_square.pressed.emit();l.select_pad(Vector2i(l.arena.world_pad(10)));l.role_buttons.ranger.pressed.emit()
	l.build_button.pressed.emit();assert(l.frame.gold==475 and l.frame.own_fighters[0].home==l.arena.formation_preview.home)
	l.ready_button.pressed.emit();for i in range(200):l.practice.advance(1.0/30.0)
	l.refresh();assert(l.frame.phase=="wave" and l.arena.formation_preview.is_empty())
	l.queue_free();await process_frame
	print("LEGION_FORMATION_PREVIEW PASS exact host rally and reach all pads left/right 1v1/4v4, native touch selection, no spend until purchase, clears on scouting/combat")
	quit()
