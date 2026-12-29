extends RefCounted
## Offline rehearsal, explicitly not matchmaking. Every bot uses the same
## legal authoritative game actions, kit, gold and timer as the local player.
## No identity, ladder, campaign, network or payment dependency.
const Team=preload("res://pvp/ranked_team_match.gd")
const HUMAN_SEAT:int=0
const BOT_ACTION_INTERVAL:int=6
const ARENAS:Array[String]=[SiegeRankedDuel.RULESET,SiegeRankedDuel.MOONBRIDGE_RULESET,SiegeRankedDuel.THUNDERFORGE_RULESET,SiegeRankedDuel.CLOCKWORK_RULESET]
const ARENA_FORMATIONS:Dictionary={
	SiegeRankedDuel.MOONBRIDGE_RULESET:[[3,2,"spirit"],[4,5,"spirit"],[6,3,"frost"],[6,4,"spirit"],[7,2,"spirit"]],
	SiegeRankedDuel.THUNDERFORGE_RULESET:[[3,2,"spirit"],[4,2,"frost"],[7,2,"spirit"],[7,3,"tide"],[4,4,"spirit"],[6,5,"frost"],[8,1,"prism"]],
	SiegeRankedDuel.CLOCKWORK_RULESET:[[3,2,"frost"],[4,2,"spirit"],[1,1,"spirit"],[6,4,"tide"],[0,4,"spirit"],[4,5,"blade"],[8,1,"prism"]]
}
const FORMATIONS:Array=[
	[[1,3,"spirit"],[4,2,"frost"],[4,4,"spirit"],[5,3,"blade"],[5,4,"spirit"]],
	[[1,3,"blade"],[4,2,"spirit"],[4,4,"frost"],[5,3,"flame"],[5,4,"spirit"]],
	[[1,3,"frost"],[4,2,"spirit"],[4,4,"blade"],[5,3,"spirit"],[5,4,"flame"]],
	[[1,3,"spirit"],[4,2,"spirit"],[4,4,"spirit"],[5,3,"frost"],[5,4,"thunder"]]
]
var game:RefCounted
var profiles:Array[Dictionary]=[]
var bot_plans:Dictionary={}
var accepted_bot_actions:int=0
var seed:int
func _init(catalog:Dictionary,size:int,training_seed:int=0,ruleset:String=SiegeRankedDuel.RULESET)->void:
	assert(size in [2,4] and ruleset in ARENAS)
	game=Team.new(catalog,size,ruleset)
	seed=posmod(training_seed,4)
	profiles.append({"name":"YOU","bot":false})
	for seat in range(1,size*2):
		profiles.append({"name":("Ally bot %d"%seat) if seat<size else ("Rival bot %d"%(seat-size+1)),"bot":true})
static func preview_geometry(catalog:Dictionary,ruleset:String)->Dictionary:
	assert(ruleset in ARENAS)
	var realm:=13 if ruleset==SiegeRankedDuel.CLOCKWORK_RULESET else (2 if ruleset==SiegeRankedDuel.THUNDERFORGE_RULESET else (1 if ruleset==SiegeRankedDuel.MOONBRIDGE_RULESET else 0))
	var board:=SiegeBattle.new(catalog.duplicate(true),realm,"normal","akira")
	match ruleset:
		SiegeRankedDuel.MOONBRIDGE_RULESET:board.configure_moonbridge_trial()
		SiegeRankedDuel.THUNDERFORGE_RULESET:board.configure_thunderforge_trial()
		SiegeRankedDuel.CLOCKWORK_RULESET:board.configure_clockwork_competitive()
		_:board.configure_crossroads_trial()
	return {"routes":[board.path.duplicate(),board.alternate_path.duplicate()],"blocked":board.blocked_cells.duplicate()}
func state()->Dictionary:
	var s:Dictionary=game.state_for(HUMAN_SEAT)
	s["offline_practice"]=true
	return s
func result()->Dictionary:
	if not game.finished:return {}
	return {"ranked":false,"offline_practice":true,"seat":HUMAN_SEAT,"result":game.result.duplicate(true)}
func human_action(op:String,fields:Dictionary={})->Dictionary:
	var command:=fields.duplicate(true)
	command["op"]=op;command["seq"]=game.next_sequence(HUMAN_SEAT)
	return game.submit(HUMAN_SEAT,command)
func bot_action(seat:int,op:String,fields:Dictionary={})->bool:
	var command:=fields.duplicate(true)
	command["op"]=op;command["seq"]=game.next_sequence(seat)
	var reply:Dictionary=game.submit(seat,command)
	if reply.get("ok",false):accepted_bot_actions+=1;return true
	return false
func formation_for(seat:int)->Array:
	if game.ruleset==SiegeRankedDuel.RULESET:return FORMATIONS[(seat+seed)%FORMATIONS.size()]
	return ARENA_FORMATIONS[game.ruleset]
func run_bot(seat:int)->void:
	var board:SiegeBattle=game.board_for(seat)
	if board.phase!="build":return
	var plan:Dictionary=bot_plans.get(seat,{})
	if plan.is_empty() or int(plan.wave)!=board.wave:
		plan={"wave":board.wave,"index":0,"next":game.tick+15+seat*3,"action_limit":formation_for(seat).size() if board.wave==0 else 2}
		bot_plans[seat]=plan
	if game.tick<int(plan.next):return
	var i:=int(plan.index)
	var limit:=int(plan.action_limit)
	if i>=limit:
		bot_action(seat,"ready");return
	if board.wave==0:
		var row:Array=formation_for(seat)[i]
		bot_action(seat,"place",{"x":row[0],"y":row[1],"kind":row[2]})
	else:
		# Earned gold only. Prefer extending the actual existing defenses.
		if game.ruleset==SiegeRankedDuel.CLOCKWORK_RULESET and i==0:
			var row:Array=[3,3,"flame"] if board.wave==1 else [7,2,"thunder"]
			bot_action(seat,"place",{"x":row[0],"y":row[1],"kind":row[2]})
		elif not board.towers.is_empty():
			var t:Dictionary=board.towers[(i+seat)%board.towers.size()]
			var cell:=Vector2i(t.cell)
			bot_action(seat,"upgrade",{"x":cell.x,"y":cell.y})
	plan.index=i+1
	plan.next=game.tick+(SiegeRankedDuel.TICK_RATE*4 if int(plan.index)==limit and board.wave>0 else BOT_ACTION_INTERVAL)
func advance_tick()->void:
	if game.finished:return
	for seat in range(1,game.team_size*2):run_bot(seat)
	game.advance_tick()
