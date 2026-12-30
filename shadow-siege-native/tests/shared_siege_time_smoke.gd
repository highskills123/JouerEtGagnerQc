extends SceneTree
func _initialize()->void:call_deferred("run")
func formation(b:SiegeSharedBoard,side:int)->void:
	for seat in range(b.team_size):
		for i in range(5):
			var kind:="prism" if side==1 and i==0 else "spirit"
			var reach:=float(b.data.towers[kind].range);var best:=Vector2i(-1,-1);var score:float=-1
			for x in range(b.extent.x):
				for y in range(b.extent.y):
					var cell:=Vector2i(x,y)
					if not b.can_build_for(seat,cell) or not b.tower_at(cell).is_empty():continue
					var n:float=0
					for index in range(b.routes[seat].size()):
						var at:Vector2=b.routes[seat][index]
						if Vector2(cell).distance_to(at)<=reach:n+=1.0+float(index)*.3 if side==1 and b.team_size==4 else 1.0
					if n>score:score=n;best=cell
			assert(b.place_for(seat,best,kind))
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for size in [2,4]:
		var m:=SiegeSharedMatch.new(catalog,size)
		formation(m.boards[0],0);formation(m.boards[1],1)
		for i in range(150):m.advance_tick()
		assert(m.combat_ticks==[0,0])
		var waits:=0
		for i in range(SiegeSharedMatch.MAX_TICKS):
			if m.phase=="build" and waits<70:
				waits+=1;var prior:=m.combat_ticks.duplicate();m.advance_tick();assert(m.combat_ticks==prior);continue
			if m.phase=="build":
				for seat in range(size*2):m.ready[seat]=true
			var phases:=[m.boards[0].phase,m.boards[1].phase];var prior:=m.combat_ticks.duplicate()
			m.advance_tick()
			for side in range(2):assert(m.combat_ticks[side]==prior[side]+(1 if phases[side]=="wave" else 0))
			if m.finished:break
		assert(m.finished and m.boards.all(func(b):return b.phase=="won" and b.lives==b.max_lives))
		assert(m.result.team_scores[0]==m.result.team_scores[1] and m.combat_ticks[0]!=m.combat_ticks[1])
		assert(m.result.reason=="combat_time" and m.winner==(0 if m.combat_ticks[0]<m.combat_ticks[1] else 1))
		var s:=SiegeSharedProjection.snapshot(m,0);assert(SiegeSharedWire.frame(s,SiegeSharedProjection.geometry(m.boards[0])) and SiegeSharedWire.result(m.result,s))
		var forged:=m.result.duplicate(true);forged.team_combat_ticks[0]+=1;assert(not SiegeSharedWire.result(forged,s))
		print("SHARED_COMBAT_TIME_REAL ",size,"v",size," equal shrine/kills, real active ticks ",m.combat_ticks," winner ",m.winner)
	print("NATIVE_SHARED_TIME PASS genuine combat-only tie break, no prep time and exact score/result projection")
	quit()
