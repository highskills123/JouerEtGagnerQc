extends SceneTree
func _initialize()->void:call_deferred("run")
func cmd(m:SiegeRuneDraftMatch,seat:int,op:String,fields:Dictionary={})->Dictionary:
	var msg:=fields.duplicate();msg.op=op;msg.seq=m.next_seq[seat];return m.submit(seat,msg)
func legal(m:SiegeRuneDraftMatch,seat:int,op:String,fields:Dictionary={})->void:
	# Advance fixed simulation ticks between legitimate human commands so
	# the real per-seat rate limit remains in force.
	if m.count[seat]>=m.ACTIONS_PER_TICK and m.last_tick[seat]==m.tick:m.advance_tick()
	assert(cmd(m,seat,op,fields).ok,op)
func best(b:SiegeRuneDraftBattle,kind:String)->Vector2i:
	var reach:=float(b.data.towers[kind].range);var cell:=Vector2i(-1,-1);var score:=0.0
	for x in range(b.board_extent().x):
		for y in range(b.board_extent().y):
			var p:=Vector2i(x,y)
			if b.path_cells.has(p) or not b.tower_at(p).is_empty():continue
			var n:=0.0
			for at in b.path:
				if Vector2(p).distance_to(at)<=reach:n+=1.0
			if n>score:score=n;cell=p
	return cell
func buy(m:SiegeRuneDraftMatch,seat:int,kind:String)->void:
	var b:=m.boards[seat]
	if b.gold<int(b.data.towers[kind].cost) or b.towers.size()>=b.guardian_capacity:return
	var p:=best(b,kind);assert(p.x>=0)
	var g:=b.gold;var rival_gold:=m.boards[1-seat].gold
	legal(m,seat,"build",{"kind":kind,"x":p.x,"y":p.y})
	assert(b.gold==g-int(b.data.towers[kind].cost) and m.boards[1-seat].gold==rival_gold)
func prepare(m:SiegeRuneDraftMatch,seat:int,offset:int,defend:bool)->void:
	var b:=m.boards[seat];var pick:=b.offers[offset%b.offers.size()]
	legal(m,seat,"draft",{"kind":pick})
	if defend:
		for kind in [pick,"spirit","blade"]:buy(m,seat,kind)
		while b.towers.size()<8 and b.gold>=125:buy(m,seat,"spirit")
	legal(m,seat,"ready")
func combat(m:SiegeRuneDraftMatch,defend_right:bool)->void:
	for i in range(15000):
		if m.phase!="wave" or m.finished:break
		for seat in range(2 if defend_right else 1):
			var b:=m.boards[seat]
			if b.phase=="wave" and b.skill_cd<=0 and not b.enemies.is_empty():
				var e:Dictionary=b.enemies[0];var p:=Vector2i(b.point(e).round());cmd(m,seat,"cast",{"x":p.x,"y":p.y})
		m.advance_tick()
	assert(m.phase!="wave" or m.finished)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var m:=SiegeRuneDraftMatch.new(data,738)
	assert(m.boards[0].gold==m.boards[1].gold and m.boards[0].offers==m.boards[1].offers and m.boards[0].path==m.boards[1].path)
	assert(not m.submit(-1,{"seq":0,"op":"ready"}).ok and not m.submit(0,{"seq":0,"op":"score","score":999}).ok and not m.submit(0,{"seq":0,"op":"draft","kind":"frost","seat":1}).ok)
	assert(not m.submit(0,{"seq":5,"op":"ready"}).ok)
	assert(not cmd(m,0,"ready").ok);assert(m.next_seq[0]==1)
	var before:=m.frame(1);assert(not before.has("rival_drafted") and not before.has("rival_gold"))
	for w in range(8):
		if m.finished:break
		assert(m.phase=="build" and m.round_number==w)
		prepare(m,0,0,true);prepare(m,1,1,true)
		assert(not cmd(m,0,"sell",{"x":0,"y":0}).ok)
		m.advance_tick()
		assert(m.phase=="wave")
		# A board may finish before its rival, but cannot start a new round.
		combat(m,true)
		print("DRAFT DUEL REAL ROUND ",w+1," score ",m.score(0)," vs ",m.score(1))
	assert(m.finished and m.result.reason=="battle_complete" and m.result.winner==m.decide() and m.boards[0].drafted!=m.boards[1].drafted)
	assert(m.result.score[0]==m.score(0) and m.result.score[1]==m.score(1))
	assert(not m.submit(0,{"seq":m.next_seq[0],"op":"ready"}).ok)
	var asymmetric:=SiegeRuneDraftMatch.new(data,738)
	for w in range(8):
		if asymmetric.finished:break
		prepare(asymmetric,0,0,true);prepare(asymmetric,1,1,false);asymmetric.advance_tick();combat(asymmetric,false)
	assert(asymmetric.finished and asymmetric.winner==0 and asymmetric.score(0)[0]>asymmetric.score(1)[0])
	var same:=SiegeRuneDraftMatch.new(data,738)
	for w in range(8):
		if same.finished:break
		prepare(same,0,0,true);prepare(same,1,0,true);same.advance_tick();combat(same,true)
	assert(same.finished and same.score(0)==same.score(1) and same.winner==-1)
	var timeout:=SiegeRuneDraftMatch.new(data,15);timeout.build_left=1;timeout.advance_tick()
	assert(timeout.phase=="wave" and timeout.boards[0].drafted==timeout.boards[1].drafted and timeout.boards[0].gold==timeout.boards[1].gold)
	print("NATIVE_RUNE_DRAFT_MATCH PASS actual fair seeded independent boards, different legal drafts, seat payments, synchronized rounds, real winner, no forged scoreboard and timeout auto-pick")
	quit()
