extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var a:=SiegeMazeArena.new();root.add_child(a);a.size=Vector2(690,820);await process_frame
	for portrait in [false,true]:
		var b:=SiegeMazeBattle.new(data,false,portrait);a.setup_battle(b)
		var cell:=Vector2i(-1,-1)
		for x in range(b.board_extent().x):
			for y in range(b.board_extent().y):
				var at:=Vector2i(x,y)
				if cell.x<0 and b.candidate_route(at)==b.path:cell=at
		assert(cell.x>=0)
		var before:=b.gold;var path:=b.path.duplicate()
		a.preview(cell);assert(a.guardian_fx_view().is_empty())
		assert(a.apply_purchase("blade") and b.gold==before-70 and b.path==path)
		var event:=a.guardian_fx_view();var id:=int(b.tower_at(cell).id)
		assert(event.action=="summon" and event.id==id and event.level==1 and event.gold_delta==70 and event.phase==0 and event.point.is_equal_approx(a.point(Vector2(cell))))
		assert(a.paid_route_fx_view().is_empty())
		a.advance_guardian_fx(.31);assert(a.guardian_fx_view().phase==1)
		a.advance_guardian_fx(.31);assert(a.guardian_fx_view().phase==2)
		a.advance_guardian_fx(.31);assert(a.guardian_fx_view().is_empty())
		before=b.gold;var price:=b.upgrade_price(cell)
		assert(a.apply_upgrade(cell) and b.gold==before-price)
		event=a.guardian_fx_view()
		assert(event.action=="upgrade" and event.id==id and event.level==2 and event.gold_delta==price)
		before=b.gold;var refund:=b.sell_value(cell)
		assert(a.apply_sell(cell) and b.gold==before+refund and b.tower_at(cell).is_empty())
		event=a.guardian_fx_view()
		assert(event.action=="sell" and event.id==id and event.gold_delta==refund and event.level==2 and a.proposed.is_empty())
		a.advance_guardian_fx(1);assert(a.guardian_fx_view().is_empty())
		a.preview(b.maze_gate);assert(not a.apply_purchase("blade") and not a.apply_upgrade(cell) and not a.apply_sell(cell) and a.guardian_fx_view().is_empty())
	a.queue_free();await process_frame
	print("NATIVE_MAZE_PAID_GUARDIAN_FX PASS actual same-route new guardian, three summon phases, paid tier upgrade, exact refund and no rejected/removed ghost")
	quit()
