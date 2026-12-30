class_name SiegeGrandEconomyBoard
extends SiegeWarEconomyBoard
## Larger shared four-player economy battlefield. Unlike the default
## six-wave Ember Exchange, eight waves on a genuine 729-cell board.
const GRAND_ECONOMY_NAME:String="Grand Ember Exchange"
const GRAND_ECONOMY_EXTENT:=Vector2i(27,27)
const GRAND_ECONOMY_SHRINE:=Vector2i(13,13)
const GRAND_ECONOMY_WAVES:int=8
const GRAND_PER_LANE:Array=[
	["scout","swift","armor","healer","hound","scout"],
	["armor","hound","shield","warden","swift","scarab"],
	["warden","scarab","armor","healer","hound","shield","swift"],
	["swift","hound","shield","warden","armor","scarab","healer"],
	["scarab","shield","warden","healer","armor","hound","swift","armor"],
	["warden","scarab","shield","healer","armor","hound","shield","scarab"],
	["warden","scarab","armor","healer","hound","shield","swift","armor","warden"],
	["warden","scarab","shield","healer","armor","hound","shield","scarab","warden"]
]
func _init(catalog:Dictionary)->void:
	super(catalog,4)
	extent=GRAND_ECONOMY_EXTENT;shrine=GRAND_ECONOMY_SHRINE
	map=map.duplicate(true);map.name=GRAND_ECONOMY_NAME;map.waves=GRAND_ECONOMY_WAVES;map.scale=1.88
	map.waveQueues=[]
	for wave_index in range(GRAND_ECONOMY_WAVES):
		var planned:Array=[]
		for kind in GRAND_PER_LANE[wave_index]:
			for lane in range(4):planned.append(kind)
		if wave_index in [3,7]:planned.append("sovereign")
		if wave_index==7:planned.append("sovereign")
		map.waveQueues.append(planned)
	path.clear();path_cells.clear();alternate_path.clear();blocked_cells.clear();routes.clear()
	# Rotationally symmetric longer turns, each route shares only the shrine.
	routes.assign(grand_routes())
	for route in routes:
		for cell in route:path_cells[Vector2i(cell)]=true
	path.assign(routes[0]);map.path=[]
	for cell in path:map.path.append([int(cell.x),int(cell.y)])
	hero_cell=Vector2(shrine)
# Pure geometry for the native private-room preview and the actual battle.
static func grand_routes()->Array[Array]:
	var result:Array[Array]=[]
	var west:Array[Vector2i]=[]
	for x in range(5):west.append(Vector2i(x,13))
	for y in range(12,7,-1):west.append(Vector2i(4,y))
	for x in range(5,10):west.append(Vector2i(x,8))
	for y in range(9,14):west.append(Vector2i(9,y))
	for x in range(10,14):west.append(Vector2i(x,13))
	for seat in range(4):
		var route:Array[Vector2]=[]
		for at in west:
			var rotated:=at-GRAND_ECONOMY_SHRINE
			for turn in range(seat):rotated=Vector2i(-rotated.y,rotated.x)
			var cell:=GRAND_ECONOMY_SHRINE+rotated
			route.append(Vector2(cell))
		result.append(route)
	return result
