extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for size in [2,4]:
		var m:=SiegeSharedMatch.new(data,size);var b:=m.boards[0]
		# Isolated explicit affordability fixture for the true formation cap,
		# not a claim of earned match progression.
		b.seat_gold[0]=1200
		var available:Array[Vector2i]=[]
		for x in range(b.extent.x):
			for y in range(b.extent.y):
				var p:=Vector2i(x,y)
				if b.can_build_for(0,p):available.append(p)
		for i in range(SiegeSharedBoard.PLAYER_TOWER_CAP):assert(b.place_for(0,available[i],"blade"))
		var a:=SiegeSharedArena.new();root.add_child(a);a.size=Vector2(680,680);await process_frame
		assert(a.setup(SiegeSharedProjection.geometry(b)) and a.apply_frame(SiegeSharedProjection.snapshot(m,0)))
		assert(a.formation_count(0)==12 and a.has_formation_index())
		for i in range(12):assert(a.owner_at(available[i])==0)
		var empty:=available[12];assert(a.owner_at(empty)==-1 and not a.build_hint(empty))
		var gold:=b.seat_gold[0];assert(not b.place_for(0,empty,"blade") and b.seat_gold[0]==gold)
		assert(b.sell_for(0,available[0]))
		# An accepted new snapshot at the SAME server tick must still update.
		assert(a.apply_frame(SiegeSharedProjection.snapshot(m,0)) and a.formation_count(0)==11 and a.owner_at(available[0])==-1 and a.build_hint(empty))
		assert(b.place_for(0,empty,"blade") and a.apply_frame(SiegeSharedProjection.snapshot(m,0)))
		assert(a.formation_count(0)==12 and a.owner_at(empty)==0 and not a.build_hint(available[0]))
		a.queue_free();await process_frame
	print("NATIVE_SHARED_FORMATION_CAP PASS actual authoritative 2/4-team guardian counts and owner cache, same tick sell/build, no fake purchase past cap")
	quit()
