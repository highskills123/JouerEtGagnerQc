extends SceneTree
const Practice=preload("res://pvp/ranked_team_practice.gd")
func _initialize()->void:call_deferred("run")
func play(data:Dictionary,size:int,level:String,ruleset:String)->Dictionary:
	var practice=Practice.new(data,size,0,ruleset,level)
	var game:RefCounted=practice.game
	var gold:int=game.board_for(0).gold
	for seat in range(size*2):
		assert(game.board_for(seat).gold==gold and game.board_for(seat).skill_cd==game.board_for(0).skill_cd)
	for row in practice.formation_for(0):
		assert(practice.human_action("place",{"x":row[0],"y":row[1],"kind":row[2]}).ok)
		practice.advance_tick()
	assert(practice.human_action("ready").ok)
	var saw_bot_spell:Dictionary={}
	var prior_casts:Dictionary={}
	var last_cast_tick:Dictionary={}
	for i in range(SiegeRankedDuel.MAX_TICKS+1):
		practice.advance_tick()
		for seat in range(1,size*2):
			var board:SiegeBattle=game.board_for(seat)
			var casts:=int(practice.accepted_bot_casts.get(seat,0))
			if casts>int(prior_casts.get(seat,0)):
				assert(board.skill_cd>0 and game.tick-int(last_cast_tick.get(seat,-10000))>=SiegeRankedDuel.TICK_RATE)
				prior_casts[seat]=casts;last_cast_tick[seat]=game.tick
			for effect in board.attack_fx:
				if effect.get("hero_spell","")=="akira":saw_bot_spell[seat]=true
		var own:SiegeBattle=game.board_for(0)
		if own.phase=="build":practice.human_action("ready")
		if game.finished:break
	assert(game.finished and not practice.result().ranked and practice.result().bot_level==level)
	if level=="veteran":
		for seat in range(1,size*2):
			assert(int(practice.accepted_bot_casts.get(seat,0))>0 and saw_bot_spell.has(seat))
		assert(not practice.accepted_bot_casts.has(0))
	else:assert(practice.accepted_bot_casts.is_empty() and saw_bot_spell.is_empty())
	print("ACTUAL_BOT_LEVEL ",size,"v",size," ",level," ",game.result.team_scores," casts ",practice.accepted_bot_casts)
	return {"scores":game.result.team_scores,"ticks":game.result.get("combat_ticks",[])}
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var standard:=play(data,2,"standard",SiegeRankedDuel.RULESET)
	var veteran:=play(data,2,"veteran",SiegeRankedDuel.RULESET)
	assert(veteran.scores[1][0]==standard.scores[1][0] and veteran.scores[1][1]>standard.scores[1][1])
	play(data,4,"veteran",SiegeRankedDuel.CLOCKWORK_RULESET)
	print("NATIVE_VETERAN_TEAM_BOTS PASS real legal ability casts with cooldown, both teams, no human automation or rank")
	quit()
