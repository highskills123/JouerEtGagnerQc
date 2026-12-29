extends SceneTree
const Practice=preload("res://pvp/ranked_team_practice.gd")
func _initialize()->void:call_deferred("run")
func play(data:Dictionary,size:int,seed:int,tactical:bool)->void:
	var practice=Practice.new(data,size,seed)
	var game:RefCounted=practice.game
	assert(practice.profiles.size()==size*2 and not practice.profiles[0].bot)
	for i in range(1,size*2):assert(practice.profiles[i].bot and game.board_for(i).gold==720)
	assert(practice.state().offline_practice and practice.result().is_empty())
	assert(not practice.human_action("score",{"score":999}).ok)
	for cell in [Vector2i(1,3),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4)]:
		assert(practice.human_action("place",{"x":cell.x,"y":cell.y,"kind":"spirit"}).ok)
		practice.advance_tick()
	assert(practice.human_action("ready").ok)
	var saw_human_projectile:=false;var saw_bot_projectile:=false;var seen_bots:Dictionary={}
	for i in range(SiegeRankedDuel.MAX_TICKS+1):
		practice.advance_tick()
		if not game.board_for(0).arrows.is_empty():saw_human_projectile=true
		for seat in range(1,size*2):
			if not game.board_for(seat).towers.is_empty():seen_bots[seat]=true
			if not game.board_for(seat).arrows.is_empty():saw_bot_projectile=true
		var own:SiegeBattle=game.board_for(0)
		if own.phase=="build":
			for tower in own.towers:
				var cell:=Vector2i(tower.cell)
				if tactical and own.upgrade_price(cell)<=own.gold:practice.human_action("upgrade",{"x":cell.x,"y":cell.y})
			practice.human_action("ready")
		elif tactical and own.phase=="wave" and own.skill_cd<=0 and not own.enemies.is_empty():
			var target:=Vector2i(own.point(own.enemies[0]).round())
			practice.human_action("cast",{"x":target.x,"y":target.y})
		if game.finished:break
	var ending:Dictionary=practice.result()
	assert(game.winner==(0 if tactical else 1))
	assert(game.finished and saw_human_projectile and saw_bot_projectile and seen_bots.size()==size*2-1)
	assert(practice.accepted_bot_actions>=4*(size*2-1))
	assert(ending.ranked==false and ending.offline_practice and not ending.has("delta") and ending.result.team_size==size)
	assert(ending.result.team_scores==[game.team_score(0),game.team_score(1)])
	assert(not practice.human_action("ready").ok)
	print("TEAM_PRACTICE_ACTUAL ",size,"v",size," ",ending.result.team_scores," bots legal actions=",practice.accepted_bot_actions)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	play(data,2,0,false);play(data,4,1,false);play(data,2,0,true);play(data,4,1,true)
	print("NATIVE_OFFLINE_TEAM_PRACTICE PASS actual 4/8-board battles, explicit bot identities, identical starting resources and legal actions, server-style scoring, weak defeats and tactical victories, no real rank")
	quit()
