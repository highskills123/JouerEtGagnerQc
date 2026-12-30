class_name SiegeSharedMatch
extends RefCounted
## Isolated server-side match controller. Two opposing genuine shared
## team boards; no client-supplied gold, scores or identity, no ladder yet.
const TICK_RATE:int=30
const BUILD_TICKS:int=30*TICK_RATE
const ACTIONS_PER_TICK:int=6
const MAX_TICKS:int=360*TICK_RATE
const MARATHON_MAX_TICKS:int=900*TICK_RATE
const PING_KINDS:Array[String]=["help","hold","focus"]
const PING_COOLDOWN:int=90
const PING_DURATION:int=120
const ALLOWED:Dictionary={"place":["seq","op","x","y","kind"],"upgrade":["seq","op","x","y"],"sell":["seq","op","x","y"],"priority":["seq","op","x","y","priority"],"ready":["seq","op"],"ping":["seq","op","kind","gate"]}
var team_size:int
var grand_shared:bool=false
var grand_marathon:bool=false
var boards:Array[SiegeSharedBoard]=[]
var next_seq:Array[int]=[]
var action_tick:Array[int]=[]
var action_count:Array[int]=[]
var ready:Dictionary={}
var pings:Dictionary={}
var last_ping:Dictionary={}
var forfeited:Dictionary={}
var tick:int=0
var combat_ticks:Array[int]=[0,0]
var build_left:int=BUILD_TICKS
var phase:String="build"
var finished:bool=false
var custom_recorded:bool=false
var winner:int=-2
var result:Dictionary={}
func _init(catalog:Dictionary,size:int,grand:bool=false,marathon:bool=false)->void:
	assert(size in [2,4] and (not marathon or (grand and size==4)));team_size=size;grand_shared=grand and size==4;grand_marathon=marathon
	for side in range(2):
		if grand_marathon:boards.append(SiegeGrandMarathonBoard.new(catalog))
		elif grand_shared:boards.append(SiegeGrandSharedBoard.new(catalog))
		else:boards.append(SiegeSharedBoard.new(catalog,size))
	for seat in range(size*2):next_seq.append(0);action_tick.append(-1);action_count.append(0)
func tick_limit()->int:return MARATHON_MAX_TICKS if grand_marathon else MAX_TICKS
func valid_seat(seat:int)->bool:return seat>=0 and seat<team_size*2
func team_of(seat:int)->int:return 0 if seat<team_size else 1
func exact_int(value:Variant,lo:int,hi:int)->bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value)==floorf(float(value)) and value>=lo and value<=hi
func reject(reason:String)->Dictionary:return {"ok":false,"reason":reason}
func submit(seat:int,command:Variant)->Dictionary:
	if not valid_seat(seat) or finished or forfeited.has(seat):return reject("closed")
	if not command is Dictionary or not command.get("op") is String or not ALLOWED.has(command.op):return reject("bad_command")
	var fields:Array=ALLOWED[command.op]
	if command.size()!=fields.size() or not fields.all(func(key):return command.has(key)):return reject("bad_fields")
	if not exact_int(command.seq,0,tick_limit()*ACTIONS_PER_TICK) or int(command.seq)!=next_seq[seat]:return reject("sequence")
	if action_tick[seat]!=tick:action_tick[seat]=tick;action_count[seat]=0
	if action_count[seat]>=ACTIONS_PER_TICK:return reject("rate")
	action_count[seat]+=1;next_seq[seat]+=1
	var ok:=false
	if command.op=="ping":
		ok=signal_gate(seat,command.kind,command.gate)
	elif command.op=="ready":
		ok=phase=="build"
		if ok:ready[seat]=true
	else:
		var board:=boards[team_of(seat)]
		var extent:=board.board_extent()
		if exact_int(command.x,0,extent.x-1) and exact_int(command.y,0,extent.y-1):
			var cell:=Vector2i(int(command.x),int(command.y));var local:=seat%team_size
			match command.op:
				"place":ok=command.kind is String and command.kind in SiegeRankedDuel.KIT and board.place_for(local,cell,command.kind)
				"upgrade":ok=board.upgrade_for(local,cell)
				"sell":ok=board.sell_for(local,cell)
				"priority":ok=command.priority is String and command.priority in SiegeBattle.PRIORITIES and board.priority_for(local,cell,command.priority)
	return {"ok":ok,"seq":next_seq[seat],"reason":"" if ok else "illegal_action"}
## Tactical signals are team-private, time-limited information only.
## They cannot change gold, damage, guardian ownership or ranked scores.
func signal_gate(seat:int,kind:Variant,gate:Variant)->bool:
	if not valid_seat(seat) or finished or forfeited.has(seat) or not kind is String or kind not in PING_KINDS or not exact_int(gate,0,team_size-1):return false
	if tick-int(last_ping.get(seat,-PING_COOLDOWN))<PING_COOLDOWN:return false
	last_ping[seat]=tick;pings[seat]={"kind":kind,"gate":int(gate),"expires":tick+PING_DURATION}
	return true
func signals_for(side:int)->Array[Dictionary]:
	var rows:Array[Dictionary]=[]
	if side not in [0,1] or finished:return rows
	for seat in range(side*team_size,(side+1)*team_size):
		if not pings.has(seat) or forfeited.has(seat):continue
		var p:Dictionary=pings[seat];var left:=int(p.expires)-tick
		if left>0:rows.append({"seat":seat%team_size,"kind":p.kind,"gate":int(p.gate),"left":left})
	return rows
func forfeit(seat:int)->void:
	if valid_seat(seat) and not finished:forfeited[seat]=true;ready.erase(seat)
func active_count(side:int)->int:
	var count:=0
	for seat in range(side*team_size,(side+1)*team_size):
		if not forfeited.has(seat):count+=1
	return count
func all_ready()->bool:
	for seat in range(team_size*2):
		if not forfeited.has(seat) and not ready.has(seat):return false
	return true
func score(board:SiegeSharedBoard)->Array[int]:
	var cleared:=board.wave if board.phase in ["won","build"] else maxi(0,board.wave-1)
	return [cleared,board.lives,board.kills]
func finish(reason:String,forced:int=-2)->void:
	if finished:return
	var a:=score(boards[0]);var b:=score(boards[1]);winner=forced
	if forced==-2:
		winner=-1
		for i in range(a.size()):
			if a[i]!=b[i]:winner=0 if a[i]>b[i] else 1;break
	var ending_reason:=reason
	if forced==-2 and winner==-1 and boards[0].phase=="won" and boards[1].phase=="won" and combat_ticks[0]!=combat_ticks[1]:
		winner=0 if combat_ticks[0]<combat_ticks[1] else 1
		ending_reason="combat_time"
	finished=true;phase="finished"
	result={"team_size":team_size,"winner":winner,"team_scores":[a,b],"team_combat_ticks":combat_ticks.duplicate(),"reason":ending_reason,"ticks":tick}
	if grand_shared:result["arena"]="grand_marathon" if grand_marathon else "grand"
func advance_tick()->void:
	if finished:return
	tick+=1
	var active_a:=active_count(0);var active_b:=active_count(1)
	if active_a==0 or active_b==0:
		finish("team_forfeit",-1 if active_a==active_b else (1 if active_a==0 else 0));return
	if tick>=tick_limit():finish("timeout");return
	if phase=="build":
		for board in boards:board.tick_fx(1.0/TICK_RATE)
		build_left=maxi(0,build_left-1)
		if build_left==0 or all_ready():
			ready.clear()
			for board in boards:
				if not board.begin_wave():finish("invalid_state",-1);return
			phase="wave"
		return
	for side in range(2):
		var board:=boards[side]
		if board.phase=="wave":
			combat_ticks[side]+=1;board.step(1.0/TICK_RATE)
		else:board.tick_fx(1.0/TICK_RATE)
	if boards.any(func(board):return board.phase=="wave"):return
	if boards.any(func(board):return board.phase in ["lost","won"]):finish("battle_complete");return
	phase="build";build_left=BUILD_TICKS;ready.clear()
