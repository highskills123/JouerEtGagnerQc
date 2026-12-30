class_name SiegeWarEconomyBoard
extends SiegeTowerWarsBoard
## Optional six-wave resource strategy, separate from normal Tower Wars.
## Original lane geometry and actual legal, directed summons retained.
const ECONOMY_NAME:String="Ember Exchange"
const ECONOMY_WAVES:int=6
const PER_LANE:Array=[
	["scout","swift","armor","healer"],
	["armor","hound","shield","warden"],
	["warden","scarab","armor","healer","hound"],
	["swift","hound","shield","warden","armor","scarab"],
	["scarab","shield","warden","healer","armor","hound","swift"],
	["warden","scarab","shield","healer","armor","hound","shield","scarab"]
]
func _init(catalog:Dictionary,size:int)->void:
	super(catalog,size)
	map=map.duplicate(true);map.name=ECONOMY_NAME;map.waves=ECONOMY_WAVES;map.waveQueues=[]
	for i in range(ECONOMY_WAVES):
		var planned:Array=[]
		for kind in PER_LANE[i]:
			for lane in range(team_size):planned.append(kind)
		if i in [2,5]:planned.append("sovereign")
		map.waveQueues.append(planned)
