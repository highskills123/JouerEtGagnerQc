extends RefCounted
## Offline rehearsal, explicitly not matchmaking. Every bot uses the same
## legal authoritative game actions, kit, gold and timer as the local player.
## No identity, ladder, campaign, network or payment dependency.
const Team=preload("res://pvp/ranked_team_match.gd")
const HUMAN_SEAT:int=0
const BOT_ACTION_INTERVAL:int=6
const VETERAN_CAST_INTERVAL:int=12
const BOT_LEVELS:Array[String]=["standard","veteran"]
const ARENAS:Array[String]=[SiegeRankedDuel.RULESET,SiegeRankedDuel.MOONBRIDGE_RULESET,SiegeRankedDuel.THUNDERFORGE_RULESET,SiegeRankedDuel.CLOCKWORK_RULESET]
const ARENA_FORMATIONS:Dictionary={
	SiegeRankedDuel.MOONBRIDGE_RULESET:[[3,2,"spirit"],[4,5,"spirit"],[6,3,"frost"],[6,4,"spirit"],[7,2,"spirit"]],
	SiegeRankedDuel.THUNDERFORGE_RULESET:[[3,2,"spirit"],[4,2,"frost"],[7,2,"spirit"],[7,3,"tide"],[4,4,"spirit"],[6,5,"frost"],[8,1,"prism"]],
	SiegeRankedDuel.CLOCKWORK_RULESET:[[3,2,"frost"],[4,2,"spirit"],[1,1,"spirit"],[6,4,"tide"],[0,4,"spirit"],[4,5,"blade"],[8,1,"prism"]]
}
# Each additional arena rematch swaps roles on legal existing pads;
# total cost/kit remains identical. The first scenario is unchanged.
const ARENA_SWAPS:Dictionary={
	SiegeRankedDuel.MOONBRIDGE_RULESET:[[2,0],[2,1],[2,4]],
	SiegeRankedDuel.THUNDERFORGE_RULESET:[[1,3],[3,4],[6,2]],
	SiegeRankedDuel.CLOCKWORK_RULESET:[[0,1],[3,4],[6,2]]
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
var bot_level:String
var recorded:bool=false
var accepted_bot_casts:Dictionary={}
var accepted_bot_aid:Array[Dictionary]=[]
func _init(catalog:Dictionary,size:int,training_seed:int=0,ruleset:String=SiegeRankedDuel.RULESET,level:String="standard")->void:
	assert(size in [2,4] and ruleset in ARENAS and level in BOT_LEVELS)
	bot_level=level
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
	s["bot_level"]=bot_level
	s["practice_variant"]=seed+1
	return s
func result()->Dictionary:
	if not game.finished:return {}
	return {"ranked":false,"offline_practice":true,"bot_level":bot_level,"practice_variant":seed+1,"seat":HUMAN_SEAT,"result":game.result.duplicate(true)}
## Local post-match coaching based only on real own shrine damage.
## Suggestions use guardians actually available in the ranked kit.
func personal_debrief()->Dictionary:
	if not game.finished:return {}
	var board:SiegeBattle=game.board_for(HUMAN_SEAT)
	var report:=board.shrine_escape_summary()
	var total:=int(report.gate_loss[0])+int(report.gate_loss[1])
	if total==0:return {"loss":0,"gate":-1,"enemy":"","enemy_loss":0,"tip":"No shrine damage. Try clearing the waves faster if the team score is tied."}
	var enemy:=""
	var worst:=0
	for kind in report.enemy_loss:
		var amount:=int(report.enemy_loss[kind])
		if amount>worst or (amount==worst and str(kind)<enemy):
			enemy=str(kind);worst=amount
	var gate:=-1 if report.gate_loss[0]==report.gate_loss[1] else (0 if report.gate_loss[0]>report.gate_loss[1] else 1)
	var tip:="Overlap guardians at bends on both routes."
	match enemy:
		"swift","hound","hourglass":tip="Place Frost or Tide near the pressure gate to slow fast enemies."
		"shield","warden":tip="Mix Prism and Frost to counter shielding near the pressure gate."
		"armor":tip="Use Spirit Archers against armored enemies, backed by control."
		"healer","binder":tip="Set a damage guardian to Support priority to remove enemy helpers."
		"titan":tip="Overlap upgraded damage and control guardians; reserve Dragon Slash for the heavy foe."
		"tempest":tip="Place Frost or Tide on the boss route to interrupt its dash."
		"chronarch":tip="Use three distinct guardians' attacks to interrupt the Chronarch countdown."
		"cog":tip="Mix different guardian damage types against adaptive armor."
	return {"loss":total,"gate":gate,"gate_loss":int(report.gate_loss[gate]) if gate>=0 else 0,"enemy":enemy,"enemy_name":str(board.data.enemies[enemy].name),"enemy_loss":worst,"tip":tip}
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
	var formation:Array=ARENA_FORMATIONS[game.ruleset].duplicate(true)
	if seed>0:
		var variant:=posmod(seed+seat-1,3)
		var pair:Array=ARENA_SWAPS[game.ruleset][variant]
		var first_kind:String=formation[pair[0]][2]
		formation[pair[0]][2]=formation[pair[1]][2]
		formation[pair[1]][2]=first_kind
	return formation
## Same legal skill area and cooldown as the human. Veteran bots prefer
## clusters, active boss shields/charges, and threats nearing the shrine.
## They never read an opposing board to choose an action.
func veteran_cast_cell(board:SiegeBattle)->Vector2i:
	var weights:Dictionary={}
	if board.phase!="wave" or board.skill_cd>0:return Vector2i(-1,-1)
	for enemy in board.enemies:
		if float(enemy.hp)<=0:continue
		var pos:=board.point(enemy)
		var progress:=float(enemy.progress)/maxf(1.0,float(board.enemy_route(enemy).size()-1))
		var weight:=1.0+progress
		if str(enemy.type) in SiegeBattle.BOSS_TYPES:weight+=3.0
		if float(enemy.get("eclipse_charge",0))>0 or float(enemy.get("chrono_charge",0))>0 or float(enemy.get("tempest_charge",0))>0:weight+=4.0
		for y in range(maxi(0,ceili(pos.y-SiegeBattle.SKILL_RADIUS)),mini(7,floori(pos.y+SiegeBattle.SKILL_RADIUS))+1):
			for x in range(maxi(0,ceili(pos.x-SiegeBattle.SKILL_RADIUS)),mini(9,floori(pos.x+SiegeBattle.SKILL_RADIUS))+1):
				var cell:=Vector2i(x,y)
				if pos.distance_to(Vector2(cell))<=SiegeBattle.SKILL_RADIUS:
					weights[cell]=float(weights.get(cell,0.0))+weight
	var best:=Vector2i(-1,-1);var score:=1.65
	for cell in weights:
		var weight:=float(weights[cell])
		if weight>score or (is_equal_approx(weight,score) and best.x>=0 and (cell.y*10+cell.x)<(best.y*10+best.x)):
			best=cell;score=weight
	return best
func cheapest_upgrade(board:SiegeBattle)->int:
	var cheapest:=-1
	for t in board.towers:
		var price:=board.upgrade_price(Vector2i(t.cell))
		if price>0 and (cheapest<0 or price<cheapest):cheapest=price
	return cheapest
## Send earned gold only when it unlocks an actual ally upgrade, while
## retaining enough for at least one legal upgrade on the donor's board.
## Both teams use this same rule; the real support command owns all limits.
func veteran_aid_target(seat:int)->int:
	var own:SiegeBattle=game.board_for(seat)
	var reserve:=cheapest_upgrade(own)
	if own.phase!="build" or reserve<0 or own.gold<reserve+Team.SUPPORT_COST:return -1
	var best:=-1;var best_lives:=100000;var best_gap:=100000
	for ally in game.support_targets(seat):
		var board:SiegeBattle=game.board_for(ally)
		var need:=cheapest_upgrade(board)-board.gold
		if need<=0 or need>Team.SUPPORT_GRANT:continue
		if board.lives<best_lives or (board.lives==best_lives and need<best_gap):
			best=ally;best_lives=board.lives;best_gap=need
	return best
func run_bot(seat:int)->void:
	var board:SiegeBattle=game.board_for(seat)
	if board.phase=="wave" and bot_level=="veteran":
		if (game.tick+seat)%VETERAN_CAST_INTERVAL!=0:return
		var target:=veteran_cast_cell(board)
		if target.x>=0 and bot_action(seat,"cast",{"x":target.x,"y":target.y}):
			accepted_bot_casts[seat]=int(accepted_bot_casts.get(seat,0))+1
			if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_VETERAN_CAST ",seat," ",game.tick)
		return
	if board.phase!="build":return
	var plan:Dictionary=bot_plans.get(seat,{})
	if plan.is_empty() or int(plan.wave)!=board.wave:
		plan={"wave":board.wave,"index":0,"next":game.tick+15+seat*3,"action_limit":formation_for(seat).size() if board.wave==0 else 2}
		bot_plans[seat]=plan
	if game.tick<int(plan.next):return
	if bot_level=="veteran" and board.wave>0:
		var ally:=veteran_aid_target(seat)
		if ally>=0:
			var before:=board.gold;var other_before:int=game.board_for(ally).gold
			if bot_action(seat,"support",{"ally":ally}):
				accepted_bot_aid.append({"from":seat,"to":ally,"wave":board.wave,"cost":before-board.gold,"grant":game.board_for(ally).gold-other_before})
				if OS.is_debug_build() and OS.has_feature("android"):print("SS_NATIVE_VETERAN_AID ",seat," ",ally," ",board.wave)
				plan.next=game.tick+BOT_ACTION_INTERVAL
				return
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
