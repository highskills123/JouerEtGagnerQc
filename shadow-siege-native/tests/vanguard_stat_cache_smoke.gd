extends SceneTree
func _initialize()->void:call_deferred("run")
func reference(kind:String,level:int)->Dictionary:
	var spec:Dictionary=SiegeVanguardBoard.role_spec(kind)
	return {"hp":float(spec.hp)*(1.0+.60*(level-1)),"damage":float(spec.damage)*(1.0+.54*(level-1)),"range":float(spec.range),"interval":float(spec.interval)*pow(.94,level-1),"speed":float(spec.speed),"block":int(spec.block),"shield":float(spec.shield)}
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var a:=SiegeVanguardBoard.new(data,4,"classic",true)
	var b:=SiegeVanguardBoard.new(data,4,"classic",false)
	var kinds:Array=SiegeVanguardBoard.roster(true).keys()
	for kind in kinds:
		for level in range(1,SiegeVanguardBoard.MAX_LEVEL+1):
			var cached:=a.fighter_stats(kind,level)
			assert(cached==reference(kind,level) and cached.is_read_only())
			assert(is_same(cached,b.fighter_stats(kind,level)))
	assert(SiegeVanguardBoard.fighter_stat_cache.size()==5)
	var sum_ref:=0.0;var sum_cached:=0.0
	var started:=Time.get_ticks_usec()
	for i in range(200000):
		var row:=reference(kinds[i%5],1+(i/5)%4)
		sum_ref+=float(row.damage)+float(row.hp)+float(row.interval)
	var direct_us:=Time.get_ticks_usec()-started
	started=Time.get_ticks_usec()
	for i in range(200000):
		var row:=a.fighter_stats(kinds[i%5],1+(i/5)%4)
		sum_cached+=float(row.damage)+float(row.hp)+float(row.interval)
	var cached_us:=Time.get_ticks_usec()-started
	assert(sum_ref==sum_cached)
	print("VANGUARD_STAT_CACHE PASS 20 exact read-only role/tier rows, shared across boards and 200000 equivalent calls; direct ",direct_us," us, cached ",cached_us," us (not FPS)")
	quit()
