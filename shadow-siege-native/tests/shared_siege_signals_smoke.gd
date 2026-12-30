extends SceneTree
func _initialize()->void:call_deferred("run")
func play(m:SiegeSharedMatch)->void:
	var n:=m.team_size;var a:=m.boards[0].seat_gold.duplicate();var b:=m.boards[1].seat_gold.duplicate()
	var original_score:=m.score(m.boards[0]);var other_score:=m.score(m.boards[1])
	assert(m.submit(0,{"op":"ping","seq":0,"kind":"help","gate":n-1}).ok)
	assert(not m.submit(0,{"op":"ping","seq":1,"kind":"focus","gate":0}).ok)
	assert(not m.submit(0,{"op":"ping","seq":2,"kind":"help","gate":n}).ok)
	assert(not m.submit(0,{"op":"ping","seq":3,"kind":"hold","gate":0,"seat":1}).ok)
	assert(m.submit(n,{"op":"ping","seq":0,"kind":"hold","gate":0}).ok)
	for seat in range(n*2):
		var f:=SiegeSharedProjection.snapshot(m,seat);assert(SiegeSharedWire.frame(f,SiegeSharedProjection.geometry(m.boards[m.team_of(seat)])))
		assert(f.pings.size()==1 and f.pings[0].seat==0 and f.pings[0].kind==("help" if seat<n else "hold"))
	assert(m.boards[0].seat_gold==a and m.boards[1].seat_gold==b and m.score(m.boards[0])==original_score and m.score(m.boards[1])==other_score)
	# Malformed rival/global seat values and forged extra fields cannot render.
	var f:=SiegeSharedProjection.snapshot(m,1);var geometry:=SiegeSharedProjection.geometry(m.boards[0])
	f.pings[0].seat=n;assert(not SiegeSharedWire.frame(f,geometry))
	f=SiegeSharedProjection.snapshot(m,1);f.pings[0].kind="arbitrary";assert(not SiegeSharedWire.frame(f,geometry))
	f=SiegeSharedProjection.snapshot(m,1);f.pings[0].team=1;assert(not SiegeSharedWire.frame(f,geometry))
	for i in range(m.PING_COOLDOWN):m.advance_tick()
	assert(m.submit(0,{"op":"ping","seq":3,"kind":"focus","gate":0}).ok)
	assert(m.signals_for(0).size()==1 and m.signals_for(0)[0].kind=="focus")
	for i in range(m.PING_DURATION):m.advance_tick()
	assert(m.signals_for(0).is_empty() and m.signals_for(1).is_empty())
	assert(m.submit(1,{"op":"ping","seq":0,"kind":"hold","gate":0}).ok);m.forfeit(1);assert(m.signals_for(0).is_empty())
	print("REAL SHARED SIGNALS ",n," team-private, gate valid, no score or gold change, cooldown/expiry/forfeit")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for n in [2,4]:
		play(SiegeSharedMatch.new(data,n));play(SiegeTowerWarsMatch.new(data,n))
	print("NATIVE_SHARED_SIGNALS PASS both real custom rulesets and team sizes, strict team-private valid ping projection and lifetime")
	quit()
