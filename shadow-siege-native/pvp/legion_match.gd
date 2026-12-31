class_name SiegeLegionMatch
extends SiegeVanguardMatch
## Separate casual Legion Camps ruleset; existing ranked Season 1 must
## never use this class or its new draft. Eight actual seat wallets.
const LEGION_RULESET:String="legion-camps-v1"
var draft_policy:String=SiegeLegionDraft.FREE
var draft_seed:int=0
func _init(data:Dictionary,policy:String,seed_value:int)->void:
	super(data,4,"classic",true)
	assert(SiegeLegionDraft.valid_policy(policy))
	draft_policy=policy;draft_seed=seed_value
	boards.clear()
	for side in range(2):boards.append(SiegeLegionBoard.new(data,policy,seed_value))
func submit(seat:int,command:Variant)->Dictionary:
	# Existing sequencing, rate and phase guarantees apply to all
	# formation actions. This mode alone uses an owned square pad ID.
	if not command is Dictionary or command.get("op") not in ["recruit","forge","release"]:return super(seat,command)
	if not valid_seat(seat) or finished or forfeited.has(seat):return reject("closed")
	var op:=str(command.op);var keys:Array=FORMATION_OPS[op]
	if command.size()!=keys.size() or not keys.all(func(k):return command.has(k)):return reject("bad_fields")
	if not exact_int(command.seq,0,tick_limit()*ACTIONS_PER_TICK) or int(command.seq)!=next_seq[seat]:return reject("sequence")
	if action_tick[seat]!=tick:action_tick[seat]=tick;action_count[seat]=0
	if action_count[seat]>=ACTIONS_PER_TICK:return reject("rate")
	action_count[seat]+=1;next_seq[seat]+=1
	var b:=boards[team_of(seat)] as SiegeLegionBoard;var local:=seat%team_size
	var accepted:=false
	if phase=="build" and b.phase=="build" and not ready.has(seat) and exact_int(command.slot,0,b.owned_pads[local].size()-1):
		match op:
			"recruit":accepted=command.kind is String and b.recruit(local,int(command.slot),str(command.kind))
			"forge":accepted=b.upgrade_fighter(local,int(command.slot))
			"release":accepted=b.sell_fighter(local,int(command.slot))
	return {"ok":accepted,"seq":next_seq[seat],"reason":"" if accepted else "illegal_legion_formation"}
func wars_view(seat:int)->Dictionary:
	var view:=super(seat)
	if not view.is_empty():view.ruleset=LEGION_RULESET
	return view
func finish(reason:String,forced:int=-2)->void:
	if finished:return
	super(reason,forced);result.ruleset=LEGION_RULESET;result.arena="legion-camps";result["draft_policy"]=draft_policy
