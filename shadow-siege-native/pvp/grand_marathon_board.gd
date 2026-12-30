class_name SiegeGrandMarathonBoard
extends SiegeGrandSharedBoard
## Isolated eight-wave ruleset for longer shared team events. Construction,
## lane ownership, shared bounties and four real routes are inherited.
## The normal three-wave Grand board is never modified.
const MARATHON_NAME:String="Grand Convergence Marathon"
const MARATHON_WAVES:int=8
const PER_LANE:Array=[
	["scout","swift","armor","healer","hound","scout"],
	["armor","hound","shield","warden","swift","scarab"],
	["warden","scarab","armor","healer","shield","hound"],
	["swift","hound","armor","hound","warden","healer","shield"],
	["scarab","shield","armor","warden","scarab","healer","hound"],
	["armor","warden","hound","scarab","shield","healer","warden","swift"],
	["hound","swift","shield","scarab","warden","armor","healer","scarab","armor"],
	["warden","shield","scarab","healer","armor","hound","warden","scarab","shield"]
]
func _init(catalog:Dictionary)->void:
	super(catalog)
	map=map.duplicate(true);map.name=MARATHON_NAME;map.waves=MARATHON_WAVES
	map.waveQueues=[]
	for wave_index in range(MARATHON_WAVES):
		var planned:Array=[]
		# Interleave equal enemies per lane so each gate experiences the
		# same actual attack profile instead of a repeated lane imbalance.
		for kind in PER_LANE[wave_index]:
			for lane in range(team_size):planned.append(kind)
		if wave_index in [2,5,7]:planned.append("sovereign")
		if wave_index==7:planned.append_array(["shield","shield","sovereign"])
		map.waveQueues.append(planned)
