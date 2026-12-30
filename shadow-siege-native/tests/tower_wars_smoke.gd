extends SceneTree
func _initialize()->void:call_deferred("run")
func command(m:SiegeTowerWarsMatch,seat:int,op:String,extra:Dictionary={})->Dictionary:
	var c:=extra.duplicate();c["op"]=op;c["seq"]=m.next_seq[seat]
	return m.submit(seat,c)
func place_all(m:SiegeTowerWarsMatch)->void:
	for side in range(2):
		var b:=m.boards[side]
		for seat in range(m.team_size):
			for i in range(4):
				var best:=Vector2i(-1,-1);var score:float=-1
				for x in range(b.extent.x):
					for y in range(b.extent.y):
						var cell:=Vector2i(x,y)
						if not b.can_build_for(seat,cell) or not b.tower_at(cell).is_empty():continue
						var n:float=0
						for at in b.routes[seat]:
							if Vector2(cell).distance_to(at)<=2.65:n+=1
						if n>score:score=n;best=cell
				assert(command(m,side*m.team_size+seat,"place",{"kind":"spirit","x":best.x,"y":best.y}).ok)
func ready_all(m:SiegeTowerWarsMatch)->void:
	for seat in range(m.team_size*2):
		if not m.ready.has(seat):command(m,seat,"ready")
func play(catalog:Dictionary,size:int)->void:
	var m:=SiegeTowerWarsMatch.new(catalog,size);place_all(m)
	var a:SiegeTowerWarsBoard=m.boards[0];var b:SiegeTowerWarsBoard=m.boards[1]
	var before:int=a.seat_gold[0]
	assert(not command(m,0,"send",{"kind":"hound","gate":0}).ok and a.seat_gold[0]==before)
	for i in range(3000):
		if m.phase=="build" and a.wave==0:ready_all(m)
		m.advance_tick()
		if m.phase=="build" and a.wave==1:break
	assert(m.phase=="build" and a.wave==1 and b.wave==1)
	var original:Array=b.wave_queue(2).duplicate();var source_queue:Array=a.wave_queue(2).duplicate()
	var base_counts:=b.upcoming_lane_counts();var gold:=a.seat_gold[0];var rival_gold:=b.seat_gold.duplicate()
	assert(not command(m,0,"send",{"kind":"hound","gate":size}).ok)
	assert(not command(m,0,"send",{"kind":"boss","gate":0}).ok)
	assert(command(m,0,"send",{"kind":"hound","gate":size-1}).ok)
	assert(command(m,0,"send",{"kind":"scout","gate":0}).ok)
	assert(a.seat_gold[0]==gold-SiegeTowerWarsMatch.PRICES.hound-SiegeTowerWarsMatch.PRICES.scout and b.seat_gold==rival_gold)
	assert(not command(m,0,"send",{"kind":"scout","gate":0}).ok)
	assert(b.wave_queue(2).slice(0,original.size())==original and b.wave_queue(2).size()==original.size()+2 and a.wave_queue(2)==source_queue)
	assert(b.upcoming_lane_counts()[size-1]==base_counts[size-1]+1 and b.upcoming_lane_counts()[0]==base_counts[0]+1)
	var seen:Dictionary={}
	for i in range(7000):
		if m.phase=="build":ready_all(m)
		m.advance_tick()
		for e in b.enemies:
			if e.get("tower_wars_sent",false):seen[str(e.type)]=int(e.lane)
		if m.finished:break
	assert(m.finished and seen.get("hound")==size-1 and seen.get("scout")==0)
	assert(m.result.team_sent==[2,0] and m.result.ruleset==SiegeTowerWarsMatch.RULESET)
	if a.phase=="won" and b.phase=="won" and a.lives==b.lives and m.combat_ticks[0]!=m.combat_ticks[1]:
		assert(m.result.reason=="combat_time" and m.winner==(0 if m.combat_ticks[0]<m.combat_ticks[1] else 1))
	print("TOWER_WARS_REAL ",size,"v",size," paid sends ",seen," result ",m.result)
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	play(catalog,2);play(catalog,4)
	print("NATIVE_TOWER_WARS PASS actual paid enemy dispatch and gate, honest forecast, safe caps, distinct result rules")
	quit()
