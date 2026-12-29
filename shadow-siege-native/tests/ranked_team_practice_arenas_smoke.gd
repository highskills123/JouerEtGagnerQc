extends SceneTree
const Practice=preload("res://pvp/ranked_team_practice.gd")
func _initialize()->void:call_deferred("run")
func play(data:Dictionary,size:int,ruleset:String,gold:int,boss:String)->void:
	var practice=Practice.new(data,size,0,ruleset)
	var game:RefCounted=practice.game
	assert(game.ruleset==ruleset and practice.state().gold==gold)
	var geo:Dictionary=Practice.preview_geometry(data,ruleset)
	assert(geo.routes[0]==game.board_for(0).path and geo.routes[1]==game.board_for(0).alternate_path and geo.blocked==game.board_for(0).blocked_cells)
	for seat in range(size*2):assert(game.board_for(seat).gold==gold)
	for row in practice.formation_for(0):
		assert(practice.human_action("place",{"x":row[0],"y":row[1],"kind":row[2]}).ok)
		practice.advance_tick()
	assert(practice.human_action("ready").ok)
	var saw_boss:=boss.is_empty();var saw_arrow:=false;var saw_bot:=false
	for i in range(SiegeRankedDuel.MAX_TICKS+1):
		practice.advance_tick()
		var board:SiegeBattle=game.board_for(0)
		if not board.arrows.is_empty():saw_arrow=true
		for seat in range(1,size*2):
			if not game.board_for(seat).arrows.is_empty():saw_bot=true
			for e in game.board_for(seat).enemies:
				if e.type==boss:saw_boss=true
		if board.phase=="build":
			if ruleset==SiegeRankedDuel.CLOCKWORK_RULESET:
				var row:Array=[3,3,"flame"] if board.wave==1 else [7,2,"thunder"]
				practice.human_action("place",{"x":row[0],"y":row[1],"kind":row[2]})
			for t in board.towers:
				var cell:=Vector2i(t.cell)
				if board.upgrade_price(cell)<=board.gold:practice.human_action("upgrade",{"x":cell.x,"y":cell.y})
			practice.human_action("ready")
		elif board.phase=="wave":
			for e in board.enemies:
				if e.type==boss:saw_boss=true
			if board.skill_cd<=0 and not board.enemies.is_empty():
				var cell:=Vector2i(board.point(board.enemies[0]).round())
				practice.human_action("cast",{"x":cell.x,"y":cell.y})
		if game.finished:break
	assert(game.finished and saw_arrow and saw_bot and saw_boss)
	assert(practice.result().result.ruleset==ruleset and not practice.result().ranked)
	assert(game.board_for(0).lives==game.board_for(0).max_lives and practice.personal_debrief().loss==0 and practice.personal_debrief().enemy=="")
	print("TEAM_PRACTICE_ARENA ",size,"v",size," ",ruleset," ",practice.result().result.team_scores," boss=",boss)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	play(data,2,SiegeRankedDuel.MOONBRIDGE_RULESET,720,"titan")
	play(data,2,SiegeRankedDuel.THUNDERFORGE_RULESET,820,"tempest")
	play(data,4,SiegeRankedDuel.CLOCKWORK_RULESET,900,"chronarch")
	print("NATIVE_TEAM_PRACTICE_ARENAS PASS true Moonbridge, Thunderforge and Clockwork defenses, different legal kits/gold, real boss encounters, no rank")
	quit()
