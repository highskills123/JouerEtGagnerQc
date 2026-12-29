class_name SiegeRankedTeamMatch
extends RefCounted
## Server-only match core for independent allied defenses. Reuses the
## authoritative 1v1 battle simulation without changing its rules or ladder.
## Global seats [0,size) are team A, [size,2*size) team B.
const TEAM_SIZES:Array[int]=[2,4]
const TEAM_PROTOCOL:String="team-match-v1"
var team_size:int
var ruleset:String
var lanes:Array[SiegeRankedDuel]=[]
var forfeited:Dictionary={}
var tick:int=0
var finished:bool=false
var winner:int=-2 # team index, -1 draw, -2 active
var result:Dictionary={}

func _init(catalog:Dictionary,size:int,arena:String=SiegeRankedDuel.RULESET)->void:
	assert(size in TEAM_SIZES,"Team match requires two or four players per side")
	assert(arena in [SiegeRankedDuel.RULESET,SiegeRankedDuel.MOONBRIDGE_RULESET,SiegeRankedDuel.THUNDERFORGE_RULESET,SiegeRankedDuel.CLOCKWORK_RULESET])
	team_size=size;ruleset=arena
	for i in range(team_size):lanes.append(SiegeRankedDuel.new(catalog,arena))

func valid_seat(seat:int)->bool:return seat>=0 and seat<team_size*2
func team_of(seat:int)->int:return (0 if seat<team_size else 1) if valid_seat(seat) else -1
func board_for(seat:int)->SiegeBattle:
	if not valid_seat(seat):return null
	return lanes[seat%team_size].boards[team_of(seat)]
func next_sequence(seat:int)->int:
	return lanes[seat%team_size].next_seq[team_of(seat)] if valid_seat(seat) else -1
func submit(seat:int,command:Variant)->Dictionary:
	# Seat comes from the authenticated session, never the command.
	if finished or not valid_seat(seat) or forfeited.has(seat):return {"ok":false,"reason":"closed"}
	return lanes[seat%team_size].submit(team_of(seat),command)
func seat_score(seat:int)->Array[int]:
	if not valid_seat(seat):return [0,0,0]
	if forfeited.has(seat):
		var old:Array=forfeited[seat]
		return [int(old[0]),0,int(old[2])]
	return lanes[seat%team_size].score_for(team_of(seat))
func team_score(team:int)->Array[int]:
	var total:Array[int]=[0,0,0]
	if team not in [0,1]:return total
	for seat in range(team*team_size,(team+1)*team_size):
		var score:=seat_score(seat)
		for i in range(3):total[i]+=score[i]
	return total
func team_combat_ticks(team:int)->int:
	var total:=0
	if team not in [0,1]:return total
	for i in range(team_size):total+=lanes[i].combat_ticks[team]
	return total
func all_cleared(team:int)->bool:
	for seat in range(team*team_size,(team+1)*team_size):
		if forfeited.has(seat) or board_for(seat).phase!="won":return false
	return true
func member_summary(seat:int)->Dictionary:
	var b:=board_for(seat)
	return {"seat":seat,"team":team_of(seat),"score":seat_score(seat),"phase":"forfeit" if forfeited.has(seat) else b.phase,"wave":b.wave}
func state_for(seat:int)->Dictionary:
	if not valid_seat(seat):return {}
	var state:=lanes[seat%team_size].state_for(team_of(seat))
	# The paired board's local match result is not the team result.
	state["seat"]=seat;state["tick"]=tick;state["finished"]=finished;state["winner"]=winner
	state["score"]=seat_score(seat);state["opponent_score"]=seat_score((seat+team_size)%(team_size*2))
	state["team_protocol"]=TEAM_PROTOCOL;state["team_size"]=team_size;state["team"]=team_of(seat)
	state["team_scores"]=[team_score(0),team_score(1)]
	state["team_combat_ticks"]=[team_combat_ticks(0),team_combat_ticks(1)]
	var members:Array[Dictionary]=[]
	for i in range(team_size*2):members.append(member_summary(i))
	state["members"]=members
	state["forfeited"]=forfeited.has(seat)
	return state
func forfeit_seat(seat:int)->void:
	# Trusted session only after reconnect grace. Preserve actual completed
	# waves and kills, zero the abandoning shrine, never stop anyone else's board.
	if finished or not valid_seat(seat) or forfeited.has(seat):return
	var b:=board_for(seat)
	if b.phase in ["won","lost"]:return
	forfeited[seat]=seat_score(seat)
	b.lives=0;b.phase="lost"
func advance_tick()->void:
	if finished:return
	tick+=1
	for lane in lanes:lane.advance_tick()
	var terminal:=true
	for seat in range(team_size*2):
		if board_for(seat).phase not in ["won","lost"]:terminal=false;break
	if not terminal and tick<SiegeRankedDuel.MAX_TICKS:return
	finished=true
	var a:=team_score(0);var b:=team_score(1)
	winner=lanes[0].compare_scores(a,b)
	var reason:="score" if winner>=0 else "draw"
	var times:Array[int]=[team_combat_ticks(0),team_combat_ticks(1)]
	# Only equally scored, fully cleared teams can win on summed active
	# combat time. Preparation, queue time and wall-clock latency never count.
	if winner==-1 and all_cleared(0) and all_cleared(1) and times[0]!=times[1]:
		winner=0 if times[0]<times[1] else 1;reason="combat_time"
	var abandons:Array[int]=[]
	for seat in forfeited:abandons.append(int(seat))
	abandons.sort()
	result={"team_protocol":TEAM_PROTOCOL,"team_size":team_size,"ruleset":ruleset,"season":SiegeRankedDuel.SEASON,"team_scores":[a,b],"team_combat_ticks":times,"winner":winner,"reason":reason,"tick":tick,"forfeited_seats":abandons}
