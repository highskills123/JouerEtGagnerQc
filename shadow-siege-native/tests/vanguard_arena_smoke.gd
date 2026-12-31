extends SceneTree
func _initialize()->void:call_deferred("run")
func cmd(m:SiegeVanguardMatch,seat:int,op:String,args:Dictionary={})->Dictionary:
	var p:Dictionary={"op":op,"seq":m.next_seq[seat]};p.merge(args);return m.submit(seat,p)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for n in [1,4]:
		var m:=SiegeVanguardMatch.new(data,n);var board:=m.boards[0] as SiegeVanguardBoard
		var a:=SiegeVanguardArena.new();root.add_child(a);a.size=Vector2(720,850)
		assert(a.setup_vanguard(SiegeVanguardProjection.geometry(board)) and a.apply_vanguard(SiegeVanguardProjection.snapshot(m,0)))
		await process_frame;await process_frame
		assert(a.tile>0 and a.extent==board.extent and (n==1 or a.extent==Vector2i(27,27)))
		assert(a.terrain.art.resource_path==(SiegeVanguardTerrain.VANGUARD_DUEL_ART if n==1 else SiegeVanguardTerrain.VANGUARD_GRAND_ART))
		assert(Vector2i(a.terrain.art.get_size())==(Vector2i(1512,936) if n==1 else Vector2i(1536,1536)))
		var cell:=Vector2i(board.routes[0][6]);assert(a.own_slot(cell)==6 and a.build_hint(cell))
		if n>1:assert(a.own_slot(Vector2i(board.routes[1][6]))==-1)
		var e:=InputEventScreenTouch.new();e.index=0;e.position=a.point(Vector2(cell));e.pressed=true;a._gui_input(e);e.pressed=false;a._gui_input(e)
		assert(a.selected==cell)
		for seat in range(n*2):
			assert(cmd(m,seat,"recruit",{"slot":6,"kind":"bulwark"}).ok and cmd(m,seat,"recruit",{"slot":8,"kind":"ranger"}).ok)
		assert(a.apply_vanguard(SiegeVanguardProjection.snapshot(m,0)) and not a.build_hint(cell) and a.fighter_at_slot(6).kind=="bulwark")
		var art:=a.actors as SiegeVanguardActors
		for role in SiegeVanguardBoard.ROLES:
			assert(art.fighter_texture({"kind":role,"mode":"idle","pose":-1})!=null)
			assert(art.fighter_texture({"kind":role,"mode":"attack","pose":2})!=null)
		for seat in range(n*2):assert(cmd(m,seat,"ready").ok)
		m.advance_tick();var saw_walk:=false;var saw_attack:=false
		for i in range(2000):
			m.advance_tick();var frame:=SiegeVanguardProjection.snapshot(m,0);assert(a.apply_vanguard(frame))
			for f in frame.fighters:
				if f.mode=="walk":saw_walk=true
				if f.mode=="attack":saw_attack=true
			if saw_walk and saw_attack and board.fighter_hits>0:break
		assert(saw_walk and saw_attack and board.fighter_distance>0 and board.fighter_hits>0)
		a.set_zoom(1,Vector2(cell));assert(a.zoom_index==1 and a.cell_at(a.point(Vector2(cell)))==cell)
		assert(not a.apply_vanguard(SiegeVanguardProjection.snapshot(m,n)))
		a.queue_free();await process_frame
	print("NATIVE_VANGUARD_ARENA PASS actual 1v1 and grand 4v4 mobile warrior state art, health, real slots/touch/zoom; no opposing view injection")
	quit()
