extends SceneTree
func _initialize()->void:call_deferred("run")
func command(m:SiegeLegionMatch,seat:int,op:String,extra:Dictionary={})->bool:
	var p:=extra.duplicate();p.op=op;p.seq=m.next_seq[seat];return bool(m.submit(seat,p).ok)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var m:=SiegeLegionMatch.new(data,"free",23,6,1)
	var g:Dictionary=JSON.parse_string(JSON.stringify(SiegeLegionProjection.geometry(m)))
	assert(SiegeLegionWire.geometry(g) and int(g.team_size)==1 and g.combined.map(func(v):return int(v))==[29,23])
	var wrong:=g.duplicate(true);wrong.team_size=4;assert(not SiegeLegionWire.geometry(wrong))
	wrong=g.duplicate(true);wrong.pads[0][0]=[14,1];assert(not SiegeLegionWire.geometry(wrong))
	for seat in range(2):
		for pair in [[10,"bulwark"],[20,"ranger"],[30,"arcanist"],[40,"vanguard"]]:assert(command(m,seat,"recruit",{"slot":pair[0],"kind":pair[1]}))
		assert(command(m,seat,"worker") and command(m,seat,"ready"))
	var planned:=0;var sent:=false
	for i in range(30000):
		if i%30==0:
			for seat in range(2):
				var f:Dictionary=JSON.parse_string(JSON.stringify(SiegeLegionProjection.snapshot(m,seat)))
				assert(SiegeLegionWire.frame(f,g),"duel frame %d / %d"%[i,seat])
				if i==0:
					assert(int(f.team)==seat and int(f.seat)==0 and f.own_fighters.size()==4 and f.camps[0].members.size()==1 and int(f.camps[0].max_lives)==320)
					var leak:=f.duplicate(true);leak.camps[1-seat].gold=99;assert(not SiegeLegionWire.frame(leak,g))
					leak=f.duplicate(true);leak.seat=1;assert(not SiegeLegionWire.frame(leak,g))
					leak=f.duplicate(true);leak.camps[0].fighters[0].at=[14,2];assert(not SiegeLegionWire.frame(leak,g))
		if m.phase=="build" and m.boards[0].wave>planned:
			planned=m.boards[0].wave
			for seat in range(2):
				var own:=m.boards[seat] as SiegeLegionBoard
				if seat==0 and m.embers[seat]>=110:
					assert(command(m,seat,"send",{"kind":"armor","gate":0}));sent=true
				for pad in [45,55,60,65]:
					if own.seat_gold[0]>=100 and own.fighter_count(0)<8 and own.fighter_in_slot(0,pad).is_empty():command(m,seat,"recruit",{"slot":pad,"kind":"vanguard"})
				assert(command(m,seat,"ready"))
		m.advance_tick()
		if m.finished:break
	assert(m.finished and sent and m.boards[0].wave==6 and m.boards[1].wave==6)
	var f:Dictionary=JSON.parse_string(JSON.stringify(SiegeLegionProjection.snapshot(m,0)))
	var r:Dictionary=JSON.parse_string(JSON.stringify(m.result))
	assert(SiegeLegionWire.frame(f,g) and SiegeLegionWire.result(r,f))
	r.team_size=4;assert(not SiegeLegionWire.result(r,f))
	print("LEGION_DUEL_WIRE PASS actual solo geometry, seat boundaries, private fields, real six waves, paid raid and authenticated result shape")
	quit()
