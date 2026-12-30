class_name SiegeSharedPracticeClient
extends SiegeSharedLabClient
## Explicit offline rehearsal. The other seats are deterministic local
## AI defenders, never network players. Uses the same real shared match
## controller, commands, resources, route geometry and view projection.
var practice_catalog:Dictionary={}
var records:SiegeCustomRecords
var record_saved:bool=false
var game:SiegeSharedMatch
var paused:bool=false
var suspended:bool=false
var accumulator:float=0.0
var candidates:Dictionary={}
var planned_wave:int=-1
var ai_actions:Dictionary={}
const AI_INTERVAL:int=8
func initialize_practice(data:Dictionary)->void:
	practice_catalog=data
	records=SiegeCustomRecords.new()
	connected=true;authenticated=true;shared_advertised=true;shared_opt_in=true;shared_enabled=true
	grand_advertised=supports_grand_practice();status="Offline rehearsal • AI allies and rivals"
func poll()->void:pass
func connect_endpoint(_url:String,_secure:bool)->Error:return ERR_UNAVAILABLE
func enable_shared()->bool:return shared_enabled
func supports_grand_practice()->bool:return true
func make_game(size:int)->SiegeSharedMatch:return SiegeSharedMatch.new(practice_catalog,size)
func allowed_action(op:String)->bool:return SiegeSharedMatch.ALLOWED.has(op)
func request_grand_queue()->bool:
	if not grand_advertised:return false
	return start_practice(4,true)
func request_shared_queue(size:int)->bool:return start_practice(size,false)
func request_marathon_practice()->bool:return start_practice(4,true,true)
func start_practice(size:int,grand:bool,marathon:bool=false)->bool:
	if not shared_enabled or size not in [2,4] or game!=null or (grand and (size!=4 or not grand_advertised)) or (marathon and not grand):return false
	game=SiegeSharedMatch.new(practice_catalog,4,true,marathon) if grand else make_game(size);shared_match_id="offline-shared-practice";shared_geometry=SiegeSharedProjection.geometry(game.boards[0]);shared_result={};shared_queued=0;shared_next_seq=0;shared_pending=false
	accumulator=0.0;paused=false;suspended=false;record_saved=false;candidates.clear();planned_wave=-1;ai_actions.clear()
	shared_state=practice_frame()
	event_received.emit({"event":"shared_start","ranked":false,"practice":true})
	return true
func leave_shared_queue()->bool:return false
func practice_frame()->Dictionary:
	var snap:=SiegeSharedProjection.snapshot(game,0)
	for member in snap.members:member["offline_ticks"]=0
	return snap
func shared_action(op:String,extra:Dictionary={})->bool:
	if game==null or game.finished or paused or suspended or not allowed_action(op):return false
	var cmd:=extra.duplicate();cmd["op"]=op;cmd["seq"]=game.next_seq[0]
	var response:=game.submit(0,cmd)
	shared_next_seq=game.next_seq[0];shared_pending=false
	publish_frame()
	event_received.emit({"event":"shared_ack","response":response})
	return bool(response.ok)
func publish_frame()->void:
	if game==null:return
	var snap:=practice_frame()
	if not SiegeSharedWire.frame(snap,shared_geometry):return
	shared_state=snap;shared_next_seq=game.next_seq[0]
	event_received.emit({"event":"shared_state"})
func ai_command(seat:int,op:String,extra:Dictionary={})->bool:
	var cmd:=extra.duplicate();cmd["op"]=op;cmd["seq"]=game.next_seq[seat]
	return bool(game.submit(seat,cmd).ok)
func ai_role(seat:int,n:int)->String:
	# Same deterministic tactical mix for both sides, never read rival
	# resources or modify HP/currency. Each seat builds from its own budget.
	if n==0:return "frost" if seat%game.team_size%2==1 else "prism"
	return "spirit" if n in [1,2,3] else "flame"
func ranked_pads(board:SiegeSharedBoard,local:int,kind:String)->Array:
	var key:="%d:%s"%[local,kind]
	if candidates.has(key):return candidates[key]
	var reach:=float(practice_catalog.towers[kind].range);var rows:Array=[]
	for x in range(board.extent.x):
		for y in range(board.extent.y):
			var cell:=Vector2i(x,y)
			if not board.can_build_for(local,cell):continue
			var value:float=0
			for lane in range(board.team_size):
				for p in board.routes[lane]:
					var d:=Vector2(cell).distance_to(p)
					if d<=reach:value+=2.0 if lane==local else .6
			if value>0:rows.append({"cell":cell,"score":value})
	rows.sort_custom(func(a,b):return a.score>b.score if not is_equal_approx(a.score,b.score) else (a.cell.x<b.cell.x if a.cell.x!=b.cell.x else a.cell.y<b.cell.y))
	var pads:Array=[]
	for row in rows:pads.append(row.cell)
	candidates[key]=pads;return pads
func ai_act(seat:int)->void:
	var local:=seat%game.team_size;var board:=game.boards[game.team_of(seat)]
	var count:=board.owned_count(local)
	var actions:=int(ai_actions.get(seat,0))
	if actions>=5:
		ai_command(seat,"ready");return
	# Real earned money in later preparation can improve its own towers.
	if board.wave>0:
		for tower in board.towers:
			if int(board.owner_by_tower.get(int(tower.id),-1))!=local or int(tower.level)>=3:continue
			var price:=board.upgrade_price_for_tower(tower)
			if price>=0 and board.seat_gold[local]>=price:
				if ai_command(seat,"upgrade",{"x":tower.cell.x,"y":tower.cell.y}):
					ai_actions[seat]=actions+1;return
	if count<8:
		var kind:=ai_role(seat,count)
		if board.seat_gold[local]<int(practice_catalog.towers[kind].cost):kind="blade"
		if board.seat_gold[local]>=int(practice_catalog.towers[kind].cost):
			for pad in ranked_pads(board,local,kind):
				if not board.tower_at(pad).is_empty():continue
				if ai_command(seat,"place",{"kind":kind,"x":pad.x,"y":pad.y}):
					ai_actions[seat]=actions+1;return
	ai_command(seat,"ready")
func advance_local(delta:float)->void:
	if game==null or game.finished or paused or suspended:return
	accumulator+=clampf(delta,0.0,.25)
	var steps:=0
	while accumulator>=1.0/SiegeSharedMatch.TICK_RATE and steps<8:
		accumulator-=1.0/SiegeSharedMatch.TICK_RATE;steps+=1
		if game.phase=="build":
			if int(game.boards[0].wave)!=planned_wave:planned_wave=int(game.boards[0].wave);ai_actions.clear()
			for seat in range(1,game.team_size*2):
				if not game.ready.has(seat) and (game.tick+seat)%AI_INTERVAL==0:ai_act(seat)
		game.advance_tick()
		if game.finished:
			shared_state=practice_frame();shared_result=game.result.duplicate(true);shared_match_id=""
			record_saved=records.record_team(game)
			game=null
			event_received.emit({"event":"shared_end","ranked":false,"practice":true,"result":shared_result})
			return
		if game.tick%3==0:publish_frame()
func set_paused(value:bool)->void:
	paused=value;accumulator=0.0
func set_suspended(value:bool)->void:
	suspended=value;accumulator=0.0
func close()->void:
	game=null;paused=false;suspended=false;accumulator=0.0;shared_enabled=false;connected=false;authenticated=false
