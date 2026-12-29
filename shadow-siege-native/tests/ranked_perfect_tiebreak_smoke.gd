extends SceneTree
func _initialize()->void:call_deferred("run")
func place(d:SiegeRankedDuel,seat:int,x:int,y:int,kind:String)->bool:
	return d.submit(seat,{"op":"place","seq":d.next_seq[seat],"x":x,"y":y,"kind":kind}).ok
func ready(d:SiegeRankedDuel,seat:int)->void:
	assert(d.submit(seat,{"op":"ready","seq":d.next_seq[seat]}).ok)
func run_duel(data:Dictionary,mirror:bool)->SiegeRankedDuel:
	var d:=SiegeRankedDuel.new(data)
	var used:Array[int]=[-1,-1]
	var first:Array=[[4,2,"spirit"],[5,2,"frost"],[7,2,"tide"],[7,0,"prism"],[2,3,"blade"],[4,3,"spirit"]]
	var second:Array=first.duplicate(true)
	if not mirror:
		second[0][2]="frost";second[1][2]="spirit"
	for seat in range(2):
		for item in (first if seat==0 else second):
			assert(place(d,seat,item[0],item[1],item[2]))
	# Build preparation is identical duration and excluded from tiebreak.
	d.advance_tick()
	for seat in range(2):ready(d,seat);used[seat]=0
	for i in range(SiegeRankedDuel.MAX_TICKS):
		for seat in range(2):
			var b:=d.boards[seat]
			if b.phase=="build" and b.wave>used[seat]:
				used[seat]=b.wave
				if b.wave==1:
					assert(place(d,seat,5,3,"flame"))
					place(d,seat,8,0,"spirit")
				if b.wave==2:
					assert(place(d,seat,8,2,"glacier"))
					d.submit(seat,{"op":"upgrade","seq":d.next_seq[seat],"x":7,"y":0})
				ready(d,seat)
		d.advance_tick()
		if d.finished:break
	return d
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var duel:=run_duel(data,false)
	assert(duel.finished and duel.result.score_a==[3,10,30] and duel.result.score_b==[3,10,30])
	assert(duel.winner==0 and duel.result.reason=="combat_time")
	assert(duel.combat_ticks[0]<duel.combat_ticks[1])
	var mirror:=run_duel(data,true)
	assert(mirror.finished and mirror.result.score_a==[3,10,30] and mirror.result.score_b==[3,10,30])
	assert(mirror.winner==-1 and mirror.result.reason=="draw" and mirror.combat_ticks[0]==mirror.combat_ticks[1])
	print("NATIVE_RANKED_TIEBREAK PASS two lawful perfect 10/10 defenses, server active combat ticks ",duel.combat_ticks,", identical strategies remain a genuine draw")
	quit()
