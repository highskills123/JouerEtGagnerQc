extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for n in [1,2,4]:
		var m:=SiegeVanguardMatch.new(data,n);var g:=SiegeVanguardProjection.geometry(m.boards[0])
		assert(SiegeVanguardWire.geometry(g))
		var bad:=g.duplicate(true);bad.routes[0][0]=[99,99];assert(not SiegeVanguardWire.geometry(bad))
		for seat in range(n*2):
			assert(m.submit(seat,{"op":"recruit","seq":0,"kind":"vanguard","slot":6}).ok)
		var f:=SiegeVanguardProjection.snapshot(m,0);assert(SiegeVanguardWire.frame(f,g))
		var copy:=f.duplicate(true);copy.fighters[0].at=[100,100];assert(not SiegeVanguardWire.frame(copy,g))
		copy=f.duplicate(true);copy.fighters[0].kind="foreign";assert(not SiegeVanguardWire.frame(copy,g))
		copy=f.duplicate(true);copy.fighters[0].progress=0;assert(not SiegeVanguardWire.frame(copy,g))
		copy=f.duplicate(true);copy.vanguard.embers=481;assert(not SiegeVanguardWire.frame(copy,g))
		copy=f.duplicate(true);copy.rival_gold=100;assert(not SiegeVanguardWire.frame(copy,g))
		if n>1:
			copy=f.duplicate(true);copy.fighters[1].forge_cost=5;assert(not SiegeVanguardWire.frame(copy,g))
		for seat in range(n*2):assert(m.submit(seat,{"op":"ready","seq":1}).ok)
		for i in range(1000):
			m.advance_tick()
			if i%3==0:
				var frame:=SiegeVanguardProjection.snapshot(m,0)
				assert(SiegeVanguardWire.frame(frame,g),"invalid live frame "+str(i))
				assert(SiegeVanguardWire.frame(JSON.parse_string(JSON.stringify(frame)),JSON.parse_string(JSON.stringify(g))),"invalid JSON live frame "+str(i))
			if m.phase!="wave" and i>0:break
	print("NATIVE_VANGUARD_WIRE PASS exact 1/2/4 geometry, real live frames, rejects bad role position wallet and rival data")
	quit()
