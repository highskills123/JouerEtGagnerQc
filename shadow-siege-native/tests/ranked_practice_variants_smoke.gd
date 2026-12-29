extends SceneTree
const Practice=preload("res://pvp/ranked_team_practice.gd")
func _initialize()->void:call_deferred("run")
func verify_layouts(data:Dictionary,ruleset:String)->void:
	var forms:Dictionary={}
	for seed in range(4):
		var p=Practice.new(data,2,seed,ruleset)
		var form:Array=p.formation_for(0)
		assert(not forms.has(JSON.stringify(form)));forms[JSON.stringify(form)]=true
		assert(p.state().practice_variant==seed+1)
		for seat in range(4):
			var b:SiegeBattle=p.game.board_for(seat)
			var rows:Array=p.formation_for(seat)
			var budget:=b.gold;var spent:=0;var seen:Dictionary={}
			for row in rows:
				var cell:=Vector2i(row[0],row[1])
				assert(not seen.has(cell) and not b.path_cells.has(cell) and not b.blocked_cells.has(cell))
				seen[cell]=true;spent+=int(data.towers[row[2]].cost)
			assert(spent<=budget)
			if ruleset!=SiegeRankedDuel.RULESET:
				var original:=0
				for row in Practice.ARENA_FORMATIONS[ruleset]:original+=int(data.towers[row[2]].cost)
				assert(spent==original)
func actual(data:Dictionary,ruleset:String,size:int,seed:int)->void:
	var p=Practice.new(data,size,seed,ruleset,"veteran")
	var g:RefCounted=p.game
	for row in p.formation_for(0):
		assert(p.human_action("place",{"x":row[0],"y":row[1],"kind":row[2]}).ok)
		p.advance_tick()
	p.human_action("ready")
	var saw_projectile:=false
	for i in range(SiegeRankedDuel.MAX_TICKS):
		p.advance_tick()
		var own:SiegeBattle=g.board_for(0)
		if own.phase=="build":p.human_action("ready")
		for seat in range(1,size*2):
			if not g.board_for(seat).arrows.is_empty():saw_projectile=true
		if g.finished:break
	assert(g.finished and p.result().practice_variant==seed+1 and not p.result().ranked and saw_projectile)
	for seat in range(1,size*2):assert(g.board_for(seat).towers.size()>=5)
	print("VARIANT_ACTUAL ",ruleset," ",size,"v",size," variant ",seed+1," ",g.result.team_scores)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for ruleset in Practice.ARENAS:verify_layouts(data,ruleset)
	actual(data,SiegeRankedDuel.MOONBRIDGE_RULESET,2,1)
	actual(data,SiegeRankedDuel.THUNDERFORGE_RULESET,2,2)
	actual(data,SiegeRankedDuel.CLOCKWORK_RULESET,4,3)
	print("NATIVE_PRACTICE_VARIANTS PASS four distinct legal formations per arena, original costs, genuine variant 2v2/4v4 battles")
	quit()
