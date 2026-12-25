extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func brute(b,first:int,count:int,wave:int)->Array[int]:
	var result:Array[int]=[0,0]
	for i in range(count):result[b.planned_lane(first+i,wave)]+=1
	return result
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var checked:=0
	for difficulty in ["normal","siege"]:
		for realm in [0,24]:
			var b=DATA.new(catalog,realm,difficulty)
			for wave in [1,3,4,5,10,41]:
				for first in range(7):
					for count in range(77):
						assert(b.lane_counts_for_span(first,count,wave)==brute(b,first,count,wave))
						checked+=1
			for wave in range(int(b.map.waves)):
				b.phase="build";b.wave=wave
				assert(b.upcoming_lane_counts()==brute(b,0,b.wave_queue(wave+1).size(),wave+1))
			b.phase="build";b.wave=0
			assert(b.begin_wave())
			while not b.queue.is_empty():
				assert(b.upcoming_lane_counts()==brute(b,b.wave_spawn_index,b.queue.size(),b.wave))
				b.spawn(str(b.queue.pop_front()))
			assert(b.upcoming_lane_counts()==[0,0])
			b.phase="lost";assert(b.upcoming_lane_counts()==[0,0])
	var survival=DATA.new(catalog,0)
	survival.survival=true
	survival.map.waves=200
	for wave in [0,19,44,99,199]:
		survival.wave=wave
		assert(survival.upcoming_lane_counts()==brute(survival,0,survival.wave_queue(wave+1).size(),wave+1))
	print("NATIVE_LANE_COUNT_CYCLES PASS ",checked," exact span comparisons, actual queue consumption and survival")
	quit()
