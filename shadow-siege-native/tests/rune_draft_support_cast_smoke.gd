extends SceneTree
func _initialize()->void:call_deferred("run")
func model(data:Dictionary,kind:String)->SiegeRuneDraftBattle:
	for seed_id in range(1,200):
		var b:=SiegeRuneDraftBattle.new(data,seed_id)
		if kind in b.offers:
			assert(b.choose_guardian(kind))
			return b
	return null
func play(data:Dictionary,kind:String)->void:
	var b:=model(data,kind);assert(b!=null and b.place(Vector2i(2,3),kind))
	var t:=b.tower_at(Vector2i(2,3))
	# Passive effects remain authoritative and independent of the cast.
	if kind=="sun":
		assert(b.place(Vector2i(2,2),"spirit"))
		var ally:=b.tower_at(Vector2i(2,2))
		assert(is_equal_approx(b.guardian_interval(ally),float(data.towers.spirit.interval)*.85))
	if kind=="weaver":
		b.hero_cell=Vector2(2,4)
		assert(is_equal_approx(b.hero_skill_recovery(),1.2))
	if kind=="warder":
		assert(b.place(Vector2i(2,2),"spirit"))
		assert(not b.warder_source(b.tower_at(Vector2i(2,2))).is_empty())
	assert(b.begin_wave());b.queue.clear()
	b.spawn("armor");var e:Dictionary=b.enemies[0];e.progress=2.0
	if kind=="dial":e.push_guard=3.0
	var hp:=float(e.hp);var guard:=float(e.push_guard)
	assert(b.start_custom_guardian_cast(t,e,float(data.towers[kind].damage)))
	b.advance_custom_guardian_casts(.15)
	assert(e.hp==hp and e.push_guard==guard and b.draft_cast_pose(t)==1)
	b.advance_custom_guardian_casts(.08)
	assert(e.hp<hp and b.draft_cast_pose(t)==2 and b.attack_fx.any(func(fx):return fx.kind=="draft_"+kind+"_impact"))
	if kind=="dial":assert(is_equal_approx(float(e.push_guard),1.8))
	assert(SiegeLocalCombatProjection.snapshot(b).towers[0].pose==2)
	b.advance_custom_guardian_casts(.4);assert(b.draft_cast_pose(t)==0)
	print("DRAFT SUPPORT REAL ",kind," HP ",hp," -> ",e.hp," delayed real contact, passive effect preserved")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	for kind in ["sun","warder","weaver","dial"]:play(data,kind)
	print("NATIVE_RUNE_DRAFT_SUPPORT_CAST PASS four remaining guardian real wind-up/contact actions and passive mechanics unchanged")
	quit()
