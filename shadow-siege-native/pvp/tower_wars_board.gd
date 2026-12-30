class_name SiegeTowerWarsBoard
extends SiegeSharedBoard
## Shared arena with actual additional purchased opponent wave units.
## The next wave's ordinary original queue remains in its original order.
var sent_lanes:Dictionary={}
func _init(catalog:Dictionary,size:int)->void:
	super(catalog,size)
	map.name="Convergence Tower Wars"
func lane_key(number:int,index:int)->String:return "%d:%d"%[number,index]
func schedule_attack(number:int,kind:String,gate:int)->bool:
	if phase!="build" or number!=wave+1 or number<2 or number>int(map.waves) or not data.enemies.has(kind) or gate<0 or gate>=team_size:return false
	var row:Array=map.waveQueues[number-1]
	if row.size()>=64:return false
	var key:=lane_key(number,row.size())
	row.append(kind);sent_lanes[key]=gate
	return true
func planned_lane(index:int,number:int)->int:
	return int(sent_lanes.get(lane_key(number,index),super(index,number)))
func spawn(kind:String,lane:int=-1)->void:
	var sent:=lane<0 and sent_lanes.has(lane_key(wave,wave_spawn_index))
	super(kind,lane)
	if sent:enemies[-1]["tower_wars_sent"]=true
