extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var d:=SiegeRankedDuel.new(data,SiegeRankedDuel.THUNDERFORGE_RULESET)
	var a:=SiegeRankedArena.new();a.setup(data,SiegeRankedDuel.THUNDERFORGE_RULESET);root.add_child(a);a.size=Vector2(690,552);await process_frame
	var b:=d.boards[0]
	assert(d.submit(0,{"op":"ready","seq":0}).ok)
	var observed:=false
	for i in range(SiegeRankedDuel.MAX_TICKS):
		var before:=b.lives
		d.advance_tick()
		var snap:=d.state_for(0)
		if b.lives>=before:continue
		for fx in snap.effects:
			if fx.kind!="shrine_hit" or not is_equal_approx(float(fx.time),float(fx.duration)):continue
			assert(int(fx.loss)==before-b.lives and snap.lives==b.lives)
			assert(Vector2(fx.tx,fx.ty)==b.path[-1])
			var info:=a.shrine_impact_info(fx,69.0)
			assert(info.text=="−%d SHRINE"%int(fx.loss) and info.at==a.point(b.path[-1]))
			assert(info.text_position.x>=0.0 and info.text_position.x+info.width<=a.size.x and info.text_position.y>=0.0 and info.text_position.y<=a.size.y)
			assert(a.shrine_impact_info({"kind":"shrine_hit","time":.4,"duration":.4,"tx":9,"ty":1},69.0).is_empty())
			observed=true
		if observed:break
	assert(observed and b.lives<10)
	a.queue_free();await process_frame
	print("NATIVE_RANKED_SHRINE_IMPACT PASS actual enemy leaks, true combined shrine loss and exact sanctuary endpoint, readable in-viewport text, no fabricated damage")
	quit()
