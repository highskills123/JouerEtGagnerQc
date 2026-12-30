extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0);b.gold=600
	assert(b.place(Vector2i(1,1),"exorcist"));b.begin_wave();b.queue.clear()
	for id in ["nullscribe","scout","scout","boss"]:b.spawn(id)
	var s:Dictionary=b.enemies[0];var near:Dictionary=b.enemies[1];var far:Dictionary=b.enemies[2];var boss:Dictionary=b.enemies[3]
	s.progress=1.0;near.progress=1.2;far.progress=8;boss.progress=1.1
	for e in [near,far,boss]:
		e.storm_mark=4.0;e.harp_time=3.0;e.quill_time=2.8;e.etcher_time=3.5;e.burn=3.0;e.slow=2.0
	s.freeze=1.0;b.update_null_scribe(s,3.0)
	assert(s.null_cd==2.2 and near.etcher_time==3.5 and SiegeNullScribeFX.visual(s).pose==0)
	s.freeze=0;b.tower_hit(b.towers[0],s,1.0);assert(s.silence==2.5)
	b.update_null_scribe(s,3.0)
	assert(s.null_cd==2.2 and near.etcher_time==3.5 and SiegeNullScribeFX.visual(s).pose==0)
	s.silence=0;b.update_null_scribe(s,2.2)
	assert(s.null_pulse==0.5 and near.storm_mark==0 and near.harp_time==0 and near.quill_time==0 and near.etcher_time==0)
	assert(near.burn==3 and near.slow==2 and far.etcher_time==3.5 and boss.etcher_time==3.5)
	assert(SiegeNullScribeFX.visual(s).pose==1 and SiegeNullScribeFX.visual(s).count==1)
	b.update_null_scribe(s,.45);assert(SiegeNullScribeFX.visual(s).pose==2)
	b.update_null_scribe(s,.4);assert(SiegeNullScribeFX.visual(s).pose==3)
	b.update_null_scribe(s,.4);assert(SiegeNullScribeFX.visual(s).pose==0 and s.null_cleanse_count==0)
	b.update_null_scribe(s,2.2);assert(SiegeNullScribeFX.visual(s).pose==0 and s.null_pulse==0)
	# No marks nearby, so no new visual despite the normal cooldown cycling.
	print("NATIVE_NULL_SCRIBE PASS actual four mark cleanse, radius, boss immunity, freeze/silence")
	quit()
