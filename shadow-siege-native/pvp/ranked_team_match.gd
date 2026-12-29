class_name SiegeRankedTeamMatch
extends RefCounted
## Server-only match core for independent allied defenses. Reuses the
## authoritative 1v1 battle simulation without changing its rules or ladder.
## Global seats [0,size) are team A, [size,2*size) team B.
const TEAM_SIZES:Array[int]=[2,4]
const TEAM_PROTOCOL:String="team-match-v1"
## Extra first-wave planning for a larger team; READY still starts earlier.
const FIRST_BUILD_TICKS:int=SiegeRankedDuel.TICK_RATE*30
const SUPPORT_COST:int=75
const SUPPORT_GRANT:int=60
const PING_KINDS:Array[String]=["gate_a","gate_b","need_aid","nice_defense"]
const PING_INTERVAL:int=120
const PING_LIFETIME:int=90
var team_size:int
var ruleset:String
var lanes:Array[SiegeRankedDuel]=[]
var forfeited:Dictionary={}
var support_sent:Dictionary={}
var support_received:Dictionary={}
var support_last:Dictionary={}
var ping_last:Dictionary={}
var tick:int=0
var finished:bool=false
var winner:int=-2 # team index, -1 draw, -2 active
var result:Dictionary={}

func _init(catalog:Dictionary,size:int,arena:String=SiegeRankedDuel.RULESET)->void:
	assert(size in TEAM_SIZES,"Team match requires two or four players per side")
	assert(arena in [SiegeRankedDuel.RULESET,SiegeRankedDuel.MOONBRIDGE_RULESET,SiegeRankedDuel.THUNDERFORGE_RULESET,SiegeRankedDuel.CLOCKWORK_RULESET])
	team_size=size;ruleset=arena
	for i in range(team_size):
		var lane:=SiegeRankedDuel.new(catalog,arena)
		lane.build_left=[FIRST_BUILD_TICKS,FIRST_BUILD_TICKS]
		lanes.append(lane)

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
	if command is Dictionary and command.get("op")=="support":return submit_support(seat,command)
	if command is Dictionary and command.get("op")=="ping":return submit_ping(seat,command)
	return lanes[seat%team_size].submit(team_of(seat),command)
func support_targets(seat:int)->Array[int]:
	var targets:Array[int]=[]
	if finished or not valid_seat(seat) or forfeited.has(seat):return targets
	var donor:=board_for(seat)
	# Post-wave resources only, after a genuinely cleared wave. Both boards
	# must be in the same preparation phase; no mid-wave or starting-gold feed.
	if donor.phase!="build" or donor.wave<1 or donor.wave>=3 or donor.gold<SUPPORT_COST or int(support_sent.get(seat,-1))==donor.wave:return targets
	for ally in range(team_of(seat)*team_size,(team_of(seat)+1)*team_size):
		if ally==seat or forfeited.has(ally):continue
		var receiver:=board_for(ally)
		if receiver.phase=="build" and receiver.wave==donor.wave and int(support_received.get(ally,-1))!=receiver.wave:targets.append(ally)
	return targets
func support_status(seat:int)->String:
	if finished or not valid_seat(seat) or forfeited.has(seat):return "closed"
	var donor:=board_for(seat)
	if donor.phase in ["won","lost"]:return "closed"
	if donor.wave<1:return "first_clear"
	if donor.phase!="build" or donor.wave>=3:return "preparation"
	if int(support_sent.get(seat,-1))==donor.wave:return "used"
	if donor.gold<SUPPORT_COST:return "gold"
	return "ready" if not support_targets(seat).is_empty() else "ally_wait"
func submit_support(seat:int,command:Dictionary)->Dictionary:
	var lane:=lanes[seat%team_size];var side:=team_of(seat)
	# Exact same sequence and per-tick budget as the existing battle commands.
	# A valid envelope consumes one sequence even when the proposed aid is illegal.
	if command.size()!=3 or not command.has("seq") or not command.has("ally"):return {"ok":false,"reason":"bad_fields"}
	if not lane.exact_int(command.seq,0,SiegeRankedDuel.MAX_TICKS*SiegeRankedDuel.ACTIONS_PER_TICK) or int(command.seq)!=lane.next_seq[side]:return {"ok":false,"reason":"sequence"}
	if lane.action_tick[side]!=lane.tick:lane.action_tick[side]=lane.tick;lane.action_count[side]=0
	if lane.action_count[side]>=SiegeRankedDuel.ACTIONS_PER_TICK:return {"ok":false,"reason":"rate"}
	lane.action_count[side]+=1;lane.next_seq[side]+=1
	if not lane.exact_int(command.ally,0,team_size*2-1) or int(command.ally) not in support_targets(seat):return {"ok":false,"reason":"support_unavailable","seq":lane.next_seq[side]}
	var ally:=int(command.ally)
	var donor:=board_for(seat);var receiver:=board_for(ally)
	donor.gold-=SUPPORT_COST;receiver.gold+=SUPPORT_GRANT
	support_sent[seat]=donor.wave;support_received[ally]=receiver.wave
	var event:Dictionary={"from":seat,"to":ally,"wave":donor.wave,"tick":tick,"cost":SUPPORT_COST,"grant":SUPPORT_GRANT}
	support_last[seat]=event;support_last[ally]=event
	return {"ok":true,"seq":lane.next_seq[side],"support":event}
## Fixed tactical callouts. No arbitrary text, target seat, score,
## resource change or opposing-team information. Authentication and
## action sequence are the same as real combat commands.
func submit_ping(seat:int,command:Dictionary)->Dictionary:
	var lane:=lanes[seat%team_size];var side:=team_of(seat)
	if command.size()!=3 or not command.has("seq") or not command.has("kind"):return {"ok":false,"reason":"bad_fields"}
	if not lane.exact_int(command.seq,0,SiegeRankedDuel.MAX_TICKS*SiegeRankedDuel.ACTIONS_PER_TICK) or int(command.seq)!=lane.next_seq[side]:return {"ok":false,"reason":"sequence"}
	if lane.action_tick[side]!=lane.tick:lane.action_tick[side]=lane.tick;lane.action_count[side]=0
	if lane.action_count[side]>=SiegeRankedDuel.ACTIONS_PER_TICK:return {"ok":false,"reason":"rate"}
	lane.action_count[side]+=1;lane.next_seq[side]+=1
	var previous:Dictionary=ping_last.get(seat,{})
	var kind:Variant=command.kind
	var board:=board_for(seat)
	if not kind is String or kind not in PING_KINDS or board.phase not in ["build","wave"] or (not previous.is_empty() and tick-int(previous.tick)<PING_INTERVAL):
		return {"ok":false,"reason":"ping_unavailable","seq":lane.next_seq[side]}
	var ping:Dictionary={"seat":seat,"kind":kind,"tick":tick}
	ping_last[seat]=ping
	return {"ok":true,"seq":lane.next_seq[side],"ping":ping.duplicate()}
func pings_for(team:int)->Array[Dictionary]:
	var recent:Array[Dictionary]=[]
	if team not in [0,1]:return recent
	for seat in range(team*team_size,(team+1)*team_size):
		var ping:Dictionary=ping_last.get(seat,{})
		if not forfeited.has(seat) and not ping.is_empty() and tick-int(ping.tick)<PING_LIFETIME:recent.append(ping.duplicate())
	return recent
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
# One immutable-for-this-call public projection for both teams. Never
# cache past an action/tick; only allied build timers are added to a view.
func shared_team_base()->Dictionary:
	var members:Array[Dictionary]=[]
	var scores:Array[Array]=[[0,0,0],[0,0,0]]
	var times:Array[int]=[0,0]
	for i in range(team_size*2):
		var summary:=member_summary(i)
		var side:=int(summary.team)
		members.append(summary)
		for field in range(3):scores[side][field]+=int(summary.score[field])
		times[side]+=lanes[i%team_size].combat_ticks[side]
	return {"team_scores":scores,"team_combat_ticks":times,"members":members}
func shared_team_state(team:int,base:Dictionary={})->Dictionary:
	var view:=shared_team_base() if base.is_empty() else base
	var members:Array[Dictionary]=[]
	for row in view.members:
		var summary:Dictionary=row.duplicate()
		if int(summary.team)==team and summary.phase=="build":
			summary["build_ticks"]=lanes[int(summary.seat)%team_size].build_left[team]
		members.append(summary)
	return {"team_scores":view.team_scores,"team_combat_ticks":view.team_combat_ticks,"members":members}
func seat_state(seat:int,shared:Dictionary)->Dictionary:
	var state:=lanes[seat%team_size].state_for(team_of(seat))
	# The paired board's local match result is not the team result.
	state["seat"]=seat;state["tick"]=tick;state["finished"]=finished;state["winner"]=winner
	state["score"]=shared.members[seat].score.duplicate();state["opponent_score"]=shared.members[(seat+team_size)%(team_size*2)].score.duplicate()
	state["team_protocol"]=TEAM_PROTOCOL;state["team_size"]=team_size;state["team"]=team_of(seat)
	# Snapshots must remain independently mutable (offline grace, transport)
	# even if they came from the same shared frame.
	state["team_scores"]=shared.team_scores.duplicate(true)
	state["team_combat_ticks"]=shared.team_combat_ticks.duplicate()
	state["members"]=shared.members.duplicate(true)
	state["forfeited"]=forfeited.has(seat)
	state["support"]={"cost":SUPPORT_COST,"grant":SUPPORT_GRANT,"targets":support_targets(seat),"status":support_status(seat)}
	if support_last.has(seat):state["support"]["last"]=support_last[seat].duplicate()
	state["ping_supported"]=true
	var own_ping:Dictionary=ping_last.get(seat,{})
	if not own_ping.is_empty():state["ping_wait_ticks"]=maxi(0,PING_INTERVAL-(tick-int(own_ping.tick)))
	var pings:=pings_for(team_of(seat))
	if not pings.is_empty():state["team_pings"]=pings
	return state
func state_for(seat:int)->Dictionary:
	if not valid_seat(seat):return {}
	return seat_state(seat,shared_team_state(team_of(seat)))
func states_for_seats(seats:Array[int])->Dictionary:
	var result:Dictionary={}
	var common:Dictionary={}
	var base:Dictionary={}
	for seat in seats:
		if not valid_seat(seat) or result.has(seat):continue
		var team:=team_of(seat)
		if base.is_empty():base=shared_team_base()
		if not common.has(team):common[team]=shared_team_state(team,base)
		result[seat]=seat_state(seat,common[team])
	return result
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
