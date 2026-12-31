extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var arena:=SiegeMazeArena.new();root.add_child(arena);arena.size=Vector2(690,820);await process_frame
	for portrait in [false,true]:
		var b:=SiegeMazeBattle.new(data,false,portrait);arena.setup_battle(b)
		assert(arena.paid_route_fx_view().is_empty())
		var candidate:=Vector2i(-1,-1)
		for cell in b.path:
			if b.candidate_route(Vector2i(cell)).size()>b.path.size():candidate=Vector2i(cell);break
		assert(candidate.x>=0)
		var before:=b.path.duplicate();var gold:=b.gold
		var proposed:=arena.preview(candidate)
		var expected:=SiegeMazeRouteDelta.compare(before,proposed)
		assert(not expected.added.is_empty() and not expected.removed.is_empty() and arena.paid_route_fx_view().is_empty() and b.gold==gold and b.path==before)
		assert(arena.apply_purchase("blade") and b.gold==gold-int(data.towers.blade.cost))
		var event:=arena.paid_route_fx_view()
		assert(event.revision==b.route_revision and event.added==expected.added and event.removed==expected.removed and event.phase==0 and event.new_cells==b.path.size())
		arena.refresh_battle();assert(arena.paid_route_fx_view()==event)
		arena.advance_paid_route_fx(.31);assert(arena.paid_route_fx_view().phase==1)
		arena.advance_paid_route_fx(.31);assert(arena.paid_route_fx_view().phase==2)
		arena.advance_paid_route_fx(.31);assert(arena.paid_route_fx_view().is_empty() and b.path==proposed)
		var sold_from:=b.path.duplicate()
		assert(b.sell(candidate));arena.refresh_battle()
		event=arena.paid_route_fx_view()
		assert(event.revision==b.route_revision and event.added==SiegeMazeRouteDelta.compare(sold_from,b.path).added and event.new_cells==before.size())
		arena.advance_paid_route_fx(1);assert(arena.paid_route_fx_view().is_empty())
		arena.preview(b.maze_gate)
		assert(not arena.apply_purchase("blade") and arena.paid_route_fx_view().is_empty())
	arena.queue_free();await process_frame
	print("NATIVE_MAZE_PAID_REROUTE_FX PASS exact actual paid classic/portrait route edges, three visual phases, sell/reopen, no preview or rejected ghost")
	quit()
