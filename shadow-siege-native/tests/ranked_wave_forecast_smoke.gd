extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var duel:=SiegeRankedDuel.new(data)
	var b:=duel.boards[0]
	var first:=duel.state_for(0)
	assert(first.forecast==duel.state_for(1).forecast and first.pending_lanes==[4,4] and first.active_lanes==[0,0])
	var by_type:Dictionary={}
	var q:=b.wave_queue(1)
	for i in range(q.size()):
		var kind:String=q[i]
		if not by_type.has(kind):by_type[kind]=[0,0]
		by_type[kind][b.planned_lane(i,1)]+=1
	for row in first.forecast:assert(row.lanes==by_type[row.type] and row.count==int(row.lanes[0])+int(row.lanes[1]))
	assert(duel.submit(0,{"seq":0,"op":"ready"}).ok)
	for i in range(50):duel.advance_tick()
	var live:=duel.state_for(0)
	assert(live.phase=="wave" and live.forecast.is_empty() and live.pending_lanes==b.upcoming_lane_counts() and live.active_lanes==b.active_lane_counts())
	assert(live.pending_lanes[0]+live.pending_lanes[1]<8 and live.active_lanes[0]+live.active_lanes[1]>0)
	assert(duel.state_for(1).forecast==first.forecast)
	print("NATIVE_RANKED_FORECAST PASS exact authoritative queued type and lane counts, current unspawned and live enemies, no rival board exposure")
	quit()
