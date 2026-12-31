extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b:=SiegeVanguardBoard.new(data,1,SiegeVanguardBoard.FOUNDRY_DUEL)
	var rival:=SiegeVanguardBoard.new(data,1,SiegeVanguardBoard.FOUNDRY_DUEL)
	assert(b.path_speed_cells==rival.path_speed_cells and b.path_speed_cells.size()==6)
	for cell in SiegeVanguardBoard.FOUNDRY_RUSH_CELLS:assert(b.path_cells.has(cell) and is_equal_approx(float(b.path_speed_cells[cell]),1.30))
	for kind in ["classic",SiegeVanguardBoard.PORTRAIT_DUEL]:assert(SiegeVanguardBoard.new(data,1,kind).path_speed_cells.is_empty())
	assert(b.begin_wave())
	var id:=-1;var normal:=0.0;var rush:=0.0;var sample_normal:=0;var sample_rush:=0
	for tick in range(6000):
		if id<0 and not b.enemies.is_empty():id=int(b.enemies[0].id)
		var enemy:Dictionary={}
		for e in b.enemies:
			if int(e.id)==id:enemy=e;break
		var before:=float(enemy.get("progress",-1))
		var factor:=b.path_speed_multiplier(enemy) if not enemy.is_empty() else 1.0
		b.step(1.0/30.0)
		if not enemy.is_empty() and float(enemy.progress)>before:
			var distance:=float(enemy.progress)-before
			if before>1.0 and before<5.0 and is_equal_approx(factor,1.0):normal+=distance;sample_normal+=1
			if before>14.0 and before<16.0 and is_equal_approx(factor,1.30):rush+=distance;sample_rush+=1
		if sample_normal>=10 and sample_rush>=10:break
	assert(sample_normal>=10 and sample_rush>=10 and is_equal_approx((rush/sample_rush)/(normal/sample_normal),1.30))
	print("NATIVE_FOUNDRY_RUSH PASS actual spawned scout movement normal ",normal/sample_normal," vs heated ",rush/sample_rush," ratio ",(rush/sample_rush)/(normal/sample_normal),"; exact same cells both sides, previous maps unchanged")
	quit()
