extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var d:Dictionary=scene.catalog
	var b=DATA.new(d,11,"siege")
	assert(b.alternating_pressure and not DATA.new(d,11,"siege","akira",true).alternating_pressure)
	assert([b.planned_lane(0,4),b.planned_lane(1,4),b.planned_lane(2,4)]==[0,0,1])
	assert([b.planned_lane(0,5),b.planned_lane(1,5),b.planned_lane(2,5)]==[1,1,0])
	assert([b.planned_lane(0,1),b.planned_lane(1,1),b.planned_lane(2,1)]==[0,1,0])
	for number in [4,5]:
		var fight=DATA.new(d,11,"siege")
		fight.wave=number-1
		var expected:Dictionary={}
		for row in fight.next_wave_intel():expected[row.type]=row.lanes
		assert(fight.begin_wave())
		var all_units:Array=fight.queue.duplicate()
		fight.queue.clear()
		var actual:Dictionary={}
		for kind in all_units:
			fight.spawn(kind)
			if not actual.has(kind):actual[kind]=[0,0]
			var enemy:Dictionary=fight.enemies[-1]
			actual[kind][enemy.lane]+=1
			assert(fight.point(enemy)==fight.enemy_route(enemy)[0])
		assert(actual==expected)
	print("NATIVE_ECLIPSE_PRESSURE PASS scouting matches both actual rotating wave assaults and nonaffected prior layouts")
	quit()
