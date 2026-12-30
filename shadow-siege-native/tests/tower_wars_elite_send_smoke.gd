extends SceneTree
func _initialize()->void:call_deferred("run")
func cmd(m:SiegeTowerWarsMatch,seat:int,op:String,args:Dictionary={})->Dictionary:
	var c:=args.duplicate();c["seq"]=m.next_seq[seat];c["op"]=op;return m.submit(seat,c)
func choose(b:SiegeSharedBoard,seat:int)->Vector2i:
	var best:=Vector2i(-1,-1);var score:float=-1
	for x in range(b.extent.x):
		for y in range(b.extent.y):
			var cell:=Vector2i(x,y)
			if not b.can_build_for(seat,cell) or not b.tower_at(cell).is_empty():continue
			var n:float=0
			for p in b.routes[seat]:
				if Vector2(cell).distance_to(p)<=2.65:n+=1
			if n>score:best=cell;score=n
	return best
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var m:=SiegeTowerWarsMatch.new(data,2)
	for side in range(2):
		var board:=m.boards[side]
		for i in range(2):
			for j in range(4):
				var cell:=choose(board,i);assert(cmd(m,side*2+i,"place",{"kind":"spirit","x":cell.x,"y":cell.y}).ok)
			cmd(m,side*2+i,"ready")
	for i in range(6000):
		m.advance_tick()
		if m.phase=="build" and m.boards[0].wave==1:break
	assert(m.phase=="build" and m.boards[0].wave==1)
	var g:int=m.boards[0].seat_gold[0]
	assert(not cmd(m,0,"send",{"kind":"healer","gate":0}).ok and not cmd(m,0,"send",{"kind":"scarab","gate":1}).ok and m.boards[0].seat_gold[0]==g)
	assert(cmd(m,0,"send",{"kind":"shield","gate":1}).ok and m.boards[0].seat_gold[0]==g-120)
	assert(cmd(m,0,"ready").ok and not m.wars_view(0).available)
	assert(not cmd(m,0,"send",{"kind":"scout","gate":0}).ok)
	for s in range(1,4):cmd(m,s,"ready")
	var shield_seen:=false
	for i in range(8000):
		m.advance_tick()
		for e in m.boards[1].enemies:
			if e.get("tower_wars_sent",false) and e.type=="shield" and e.lane==1:shield_seen=true
		if m.phase=="build" and m.boards[0].wave==2:break
	assert(shield_seen and m.phase=="build" and m.boards[0].wave==2)
	var a:int=m.boards[0].seat_gold[0];var b:int=m.boards[0].seat_gold[1]
	assert(a>=185 and b>=240)
	assert(cmd(m,0,"send",{"kind":"healer","gate":0}).ok and m.boards[0].seat_gold[0]==a-185)
	assert(cmd(m,1,"send",{"kind":"scarab","gate":1}).ok and m.boards[0].seat_gold[1]==b-240)
	assert(m.wars_view(0).last.kind=="healer" and m.wars_view(1).last.kind=="scarab" and m.wars_view(2).last.is_empty())
	assert(m.wars_view(0).outgoing==[1,1] and m.wars_view(0).incoming==[0,0] and m.wars_view(2).incoming==[1,1] and m.wars_view(2).outgoing==[0,0])
	var snapshot:=SiegeSharedProjection.snapshot(m,2);assert(SiegeSharedWire.frame(snapshot,SiegeSharedProjection.geometry(m.boards[1])))
	assert(snapshot.tower_wars.unlocks.healer==3 and snapshot.tower_wars.unlocks.scarab==3)
	var seen:Dictionary={}
	for i in range(9000):
		if m.phase=="build":
			for s in range(4):
				if not m.ready.has(s):cmd(m,s,"ready")
		m.advance_tick()
		for e in m.boards[1].enemies:
			if e.get("tower_wars_sent",false):seen[e.type]=e.lane
		if m.finished:break
	assert(m.finished and seen.get("healer")==0 and seen.get("scarab")==1 and m.result.team_sent==[3,0])
	print("NATIVE_TOWER_WARS_ELITE PASS actual shield, delayed healer/scarab send unlocks, ready lock, exact paid receipts, real spawned elite enemies and result")
	quit()
