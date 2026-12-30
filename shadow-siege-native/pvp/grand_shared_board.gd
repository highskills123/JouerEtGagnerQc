class_name SiegeGrandSharedBoard
extends SiegeSharedBoard
## Optional larger 4-player-per-team battlefield. Existing Convergence
## remains identical; no changed ranked ladder or default queue geometry.
const GRAND_NAME:String="Grand Convergence"
const GRAND_EXTENT:=Vector2i(27,27)
func _init(catalog:Dictionary)->void:
	super(catalog,4)
	extent=GRAND_EXTENT;shrine=Vector2i(13,13)
	map=map.duplicate(true);map.name=GRAND_NAME;map.scale=1.85
	map.waveQueues=[[],[],[]]
	for i in range(4):
		map.waveQueues[0].append_array(["scout","swift","armor","healer","hound","scout"])
		map.waveQueues[1].append_array(["armor","hound","shield","warden","swift","scarab"])
		map.waveQueues[2].append_array(["warden","scarab","armor","healer","shield","hound"])
	map.waveQueues[2].append("sovereign")
	path.clear();path_cells.clear();alternate_path.clear();blocked_cells.clear();routes.clear()
	var west:Array[Vector2]=[]
	for x in range(5):west.append(Vector2(x,13))
	for y in range(12,8,-1):west.append(Vector2(4,y))
	for x in range(5,10):west.append(Vector2(x,9))
	for y in range(10,14):west.append(Vector2(9,y))
	for x in range(10,14):west.append(Vector2(x,13))
	for seat in range(4):
		var route:Array[Vector2]=[]
		for at in west:
			var rotated:=Vector2i(at)-shrine
			for turn in range(seat):rotated=Vector2i(-rotated.y,rotated.x)
			var cell:=shrine+rotated;route.append(Vector2(cell));path_cells[cell]=true
		routes.append(route)
	path.assign(routes[0]);map.path=[]
	for cell in path:map.path.append([int(cell.x),int(cell.y)])
	hero_cell=Vector2(shrine)
