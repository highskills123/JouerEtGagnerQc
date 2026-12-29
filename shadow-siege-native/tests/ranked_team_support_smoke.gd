extends SceneTree
const TeamMatch=preload("res://pvp/ranked_team_match.gd")
func _initialize()->void:call_deferred("run")
func command(game:RefCounted,seat:int,ally:int)->Dictionary:
	return game.submit(seat,{"op":"support","seq":game.next_sequence(seat),"ally":ally})
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var game=TeamMatch.new(data,4)
	assert(game.support_targets(0).is_empty() and game.support_status(0)=="first_clear")
	assert(not command(game,0,1).ok and game.board_for(0).gold==720)
	for cell in [Vector2i(1,3),Vector2i(2,2),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4)]:
		for seat in range(4):game.submit(seat,{"seq":game.next_sequence(seat),"op":"place","kind":"spirit","x":cell.x,"y":cell.y})
		game.advance_tick()
	for seat in range(8):assert(game.submit(seat,{"seq":game.next_sequence(seat),"op":"ready"}).ok)
	assert(not command(game,0,1).ok)
	for i in range(SiegeRankedDuel.MAX_TICKS):
		game.advance_tick()
		if game.board_for(0).phase=="build" and game.board_for(0).wave==1:break
	assert(game.board_for(0).phase=="build" and game.board_for(1).phase=="build" and game.board_for(2).phase=="build")
	assert(game.support_targets(0)==[1,2,3] and game.support_status(0)=="ready")
	var a:int=game.board_for(0).gold;var b:int=game.board_for(1).gold;var c:int=game.board_for(2).gold;var remote:int=game.board_for(4).gold
	assert(not command(game,0,4).ok and game.board_for(4).gold==remote)
	assert(not game.submit(0,{"op":"support","seq":game.next_sequence(0),"ally":1,"amount":9000}).ok)
	var before_seq:int=game.next_sequence(0)
	var sent:Dictionary=command(game,0,1)
	assert(sent.ok and game.board_for(0).gold==a-75 and game.board_for(1).gold==b+60)
	assert(not game.submit(0,{"op":"support","seq":before_seq,"ally":1}).ok)
	assert(not command(game,0,3).ok and not command(game,2,1).ok and game.board_for(2).gold==c)
	assert(game.support_status(0)=="used" and game.state_for(0).support.targets.is_empty() and game.state_for(1).support.last.from==0 and game.state_for(1).support.last.grant==60)
	assert(not game.state_for(4).support.has("last"))
	# After receiving real aid, the teammate may use their own legal budget.
	assert(command(game,2,3).ok)
	game.forfeit_seat(3)
	assert(not command(game,1,3).ok)
	print("NATIVE_TEAM_SUPPORT PASS earned gold only after actual wave clear, fixed 75/60 cost, same ally preparation, capped one send/receive, replay and cross-team injection rejected, own-only event")
	quit()
