extends SceneTree
func _initialize()->void:call_deferred("run")
func cmd(m:SiegeLegionMatch,seat:int,op:String,extra:Dictionary={})->bool:
	var command:=extra.duplicate();command.op=op;command.seq=m.next_seq[seat];return bool(m.submit(seat,command).ok)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var m:=SiegeLegionMatch.new(data,"free",17,6,1);var b:=m.boards[0] as SiegeLegionBoard
	for pair in [[10,"ironclad"],[20,"frostbow"],[30,"stormshot"]]:
		assert(cmd(m,0,"recruit",{"slot":pair[0],"kind":pair[1]}));m.advance_tick()
	assert(cmd(m,0,"worker") and b.seat_gold[0]==60)
	assert(cmd(m,1,"recruit",{"slot":10,"kind":"ranger"}))
	for seat in range(2):assert(cmd(m,seat,"ready"))
	var seen:Dictionary={};var flight:Dictionary={};var impacts:=0;var melee:=false
	for tick in range(16000):
		m.advance_tick()
		for f in SiegeLegionProjection.snapshot(m,0).own_fighters:
			if f.mode=="attack" and f.pose==2:seen[f.kind]=true
		for arrow in b.arrows:
			if arrow.position.distance_to(arrow.origin)>.02:flight[arrow.source.role]=true
		impacts=b.ranged_impacts
		melee=melee or b.fighter_hits>b.ranged_impacts
		if seen.size()==3 and flight.has("frostbow") and flight.has("stormshot") and impacts>=2 and melee:break
		if m.phase=="build" and b.wave>=1:break
	assert(seen.size()==3 and flight.has("frostbow") and flight.has("stormshot") and impacts>=2 and melee)
	print("LEGION_SHOWCASE PASS same legal 600G installed scenario, all three original combat poses, both ranged projectiles and tank melee")
	quit()
