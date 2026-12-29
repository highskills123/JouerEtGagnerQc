extends SceneTree
func _initialize()->void:call_deferred("run")
func legacy_links(b:SiegeBattle)->Array[Dictionary]:
	var result:Array[Dictionary]=[]
	for e in b.enemies:
		var source:=b.lantern_source(e)
		if source.is_empty():continue
		var origin:=b.point(source);var pos:=b.point(e)
		result.append({"from_id":source.id,"to_id":e.id,"x":origin.x,"y":origin.y,"tx":pos.x,"ty":pos.y})
	return result
func projected_links(b:SiegeBattle)->Array[Dictionary]:
	var result:Array[Dictionary]=[]
	var sources:=SiegeRankedDuel.snapshot_ward_sources(b)
	for e in b.enemies:
		var link:=SiegeRankedDuel.projected_ward_link(e,b.point(e),sources)
		if not link.is_empty():result.append(link)
	return result
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	# Isolated maximum-kit benchmark fixture, not a ranked result or
	# extra gold given to any real user. Every placement/upgrade legal.
	var duel:=SiegeRankedDuel.new(data,SiegeRankedDuel.MOONBRIDGE_RULESET)
	var b:=duel.boards[0];b.gold=20000
	for y in range(8):
		for x in range(10):
			if b.towers.size()>=12:break
			b.place(Vector2i(x,y),SiegeRankedDuel.KIT[b.towers.size()%SiegeRankedDuel.KIT.size()])
		if b.towers.size()>=12:break
	assert(b.towers.size()==12)
	for i in range(12):
		for level in range(i%5):assert(b.upgrade(Vector2i(b.towers[i].cell)))
	var state:=duel.state_for(0)
	for i in range(12):
		var t:Dictionary=b.towers[i];var cell:=Vector2i(t.cell)
		var quote:Dictionary=state.towers[i]
		assert(quote.upgrade_cost==b.upgrade_price(cell) and quote.sell_value==b.sell_value(cell))
		assert(quote.upgrade_cost==(-1 if int(t.level)>=5 else roundi(float(data.towers[t.type].cost)*(0.8+0.35*float(t.level)))))
		assert(quote.sell_value==floori(float(t.spent)*0.6))
	b.phase="wave"
	for kind in ["warden","warder" if data.enemies.has("warder") else "shield","warden","scout","titan","healer","armor","swift"]:
		b.spawn(kind,0);b.enemies[-1].progress=2.0
	for i in range(20):
		b.spawn("scout" if i%2==0 else "swift",i%2);b.enemies[-1].progress=2.0+float(i%3)*0.2
	assert(not legacy_links(b).is_empty())
	assert(duel.state_for(0).ward_links==legacy_links(b) and projected_links(b)==legacy_links(b))
	b.enemies[0].freeze=1.0
	assert(duel.state_for(0).ward_links==legacy_links(b) and projected_links(b)==legacy_links(b))
	b.enemies[2].ward_muted=2.0
	assert(duel.state_for(0).ward_links.is_empty() and legacy_links(b).is_empty())
	b.enemies[0].freeze=0.0;b.enemies[2].ward_muted=0.0
	var expected:=legacy_links(b)
	var legacy_samples:Array[int]=[];var direct_samples:Array[int]=[]
	var old_sum:=0;var new_sum:=0
	for sample in range(5):
		var start:=Time.get_ticks_usec()
		for j in range(350):
			for t in b.towers:
				var cell:=Vector2i(t.cell);old_sum+=b.upgrade_price(cell)+b.sell_value(cell)
			old_sum+=legacy_links(b).size()
		legacy_samples.append(Time.get_ticks_usec()-start)
		start=Time.get_ticks_usec()
		for j in range(350):
			for t in b.towers:new_sum+=b.upgrade_price_for_tower(t)+b.sell_value_for_tower(t)
			new_sum+=projected_links(b).size()
		direct_samples.append(Time.get_ticks_usec()-start)
	assert(old_sum==new_sum and projected_links(b)==expected)
	legacy_samples.sort();direct_samples.sort()
	assert(direct_samples[2]<legacy_samples[2])
	print("NATIVE_RANKED_PROJECTION PASS exact quotes, ward first-source order, freeze/mute, 12 legal fixture towers and 28 enemies; 350 alternating projections median ",legacy_samples[2],"us old vs ",direct_samples[2],"us retained")
	quit()
