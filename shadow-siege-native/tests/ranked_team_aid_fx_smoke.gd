extends SceneTree
const TeamMatch=preload("res://pvp/ranked_team_match.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var game=TeamMatch.new(data,2)
	var source:=SiegeRankedArena.new();source.setup(data,SiegeRankedDuel.RULESET)
	var target:=SiegeRankedArena.new();target.setup(data,SiegeRankedDuel.RULESET)
	assert(source.team_aid_visual().is_empty())
	for cell in [Vector2i(1,3),Vector2i(2,2),Vector2i(4,2),Vector2i(4,4),Vector2i(5,3),Vector2i(5,4)]:
		for seat in range(2):game.submit(seat,{"seq":game.next_sequence(seat),"op":"place","kind":"spirit","x":cell.x,"y":cell.y})
		game.advance_tick()
	for seat in range(4):assert(game.submit(seat,{"seq":game.next_sequence(seat),"op":"ready"}).ok)
	for i in range(SiegeRankedDuel.MAX_TICKS):
		game.advance_tick()
		if game.board_for(0).phase=="build" and game.board_for(0).wave==1:break
	assert(game.submit(0,{"op":"support","seq":game.next_sequence(0),"ally":1}).ok)
	source.apply_snapshot(game.state_for(0));target.apply_snapshot(game.state_for(1))
	var from:=source.team_aid_visual();var to:=target.team_aid_visual()
	assert(from.amount==-75 and not from.receiving and to.amount==60 and to.receiving and from.cell==target.routes[0][-1])
	for i in range(18):game.advance_tick()
	source.apply_snapshot(game.state_for(0));target.apply_snapshot(game.state_for(1));assert(is_equal_approx(source.team_aid_visual().progress,.5))
	target.apply_snapshot(game.state_for(2));assert(target.team_aid_visual().is_empty())
	for i in range(18):game.advance_tick()
	source.apply_snapshot(game.state_for(0));assert(source.team_aid_visual().is_empty())
	source.free();target.free()
	print("NATIVE_TEAM_AID_FX PASS actual post-wave team transfer, directional gold cue, exact 36-tick expiry, no opponent effect")
	quit()
