extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var a:Array[Vector2]=[Vector2(0,1),Vector2(1,1),Vector2(2,1),Vector2(3,1)]
	var b:Array[Vector2]=[Vector2(0,1),Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(2,1),Vector2(3,1)]
	var d:=SiegeMazeRouteDelta.compare(a,b)
	assert(d.delta==2 and d.added.size()==3 and d.removed.size()==1 and d.retained.size()==2)
	assert(d.added[0]==Vector4i(0,1,0,0) and d.removed[0]==Vector4i(0,1,1,1))
	assert(d.old_cells==4 and d.new_cells==6)
	var same:=SiegeMazeRouteDelta.compare(a,a)
	assert(same.added.is_empty() and same.removed.is_empty() and same.retained.size()==3 and same.delta==0)
	var reverse:Array[Vector2]=[Vector2(3,1),Vector2(2,1),Vector2(1,1),Vector2(0,1)]
	var reversed:=SiegeMazeRouteDelta.compare(a,reverse)
	assert(reversed.added.is_empty() and reversed.removed.is_empty() and reversed.retained[0]==Vector4i(3,1,2,1))
	var empty:Array[Vector2]=[]
	assert(SiegeMazeRouteDelta.compare(a,empty).is_empty())
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for hard in [false,true]:
		var maze:=SiegeMazeBattle.new(catalog,hard)
		var prior:=maze.path.duplicate();var gold:=maze.gold
		var candidate:=maze.candidate_route(Vector2i(1,5))
		var delta:=SiegeMazeRouteDelta.compare(prior,candidate)
		assert(delta.delta>0 and delta.retained.size()+delta.added.size()==candidate.size()-1 and delta.retained.size()+delta.removed.size()==prior.size()-1)
		assert(maze.path==prior and maze.gold==gold and maze.towers.is_empty())
		assert(maze.place(Vector2i(1,5),"blade") and maze.path==candidate and maze.gold==gold-int(catalog.towers.blade.cost))
	print("NATIVE_MAZE_DELTA_GEOMETRY PASS exact geometric edge comparison, reversal, unchanged preview, actual legal detour in Story and Heroic")
	quit()
