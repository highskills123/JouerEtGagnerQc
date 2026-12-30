extends SceneTree
func _initialize()->void:call_deferred("run")
func model(data:Dictionary,kind:String)->SiegeRuneDraftBattle:
	var b:SiegeRuneDraftBattle
	for seed_id in range(1,100):
		var try_b:=SiegeRuneDraftBattle.new(data,seed_id)
		if kind in try_b.offers:b=try_b;break
	assert(b!=null and b.choose_guardian(kind) and b.place(Vector2i(2,3),kind) and b.begin_wave())
	b.queue.clear()
	return b
func bell(data:Dictionary)->void:
	var b:=model(data,"bell");var t:=b.tower_at(Vector2i(2,3))
	b.spawn("armor");var target:Dictionary=b.enemies[-1];target.progress=2.0
	b.spawn("armor");var escaped:Dictionary=b.enemies[-1];escaped.progress=2.2
	var before:float=target.hp;var other_before:float=escaped.hp
	assert(b.start_custom_guardian_cast(t,target,float(data.towers.bell.damage)))
	b.advance_custom_guardian_casts(.30)
	assert(target.hp==before and escaped.hp==other_before and b.draft_cast_pose(t)==1)
	escaped.progress=8.0
	b.advance_custom_guardian_casts(.26)
	assert(target.hp<before and escaped.hp==other_before and target.slow>0 and b.draft_cast_pose(t)==2)
	assert(b.attack_fx.any(func(fx):return fx.kind=="draft_bell_impact"))
	b.advance_custom_guardian_casts(.40);assert(b.draft_cast_pose(t)==0)
	print("DRAFT BELL REAL delayed stationary echo damages actual target, moving foe escapes")
func moon(data:Dictionary)->void:
	var b:=model(data,"moon");var t:=b.tower_at(Vector2i(2,3))
	b.spawn("armor");var enemy:Dictionary=b.enemies[-1];enemy.progress=2.0
	# Use actual high-HP boss to observe three nonlethal consecutive hits.
	b.enemies.clear();b.spawn("sovereign");enemy=b.enemies[-1];enemy.progress=2.0
	var damages:Array[float]=[]
	for i in range(3):
		var before:float=enemy.hp+enemy.shield
		assert(b.start_custom_guardian_cast(t,enemy,float(data.towers.moon.damage)))
		b.advance_custom_guardian_casts(.15);assert(is_equal_approx(enemy.hp+enemy.shield,before) and b.draft_cast_pose(t)==1)
		b.advance_custom_guardian_casts(.08)
		damages.append(before-float(enemy.hp+enemy.shield))
		assert(b.draft_cast_pose(t)==2)
		b.advance_custom_guardian_casts(.40)
	assert(damages[0]>0 and is_equal_approx(damages[0],damages[1]) and is_equal_approx(damages[2],2*damages[0]))
	assert(int(t.moon_hits)==0)
	print("DRAFT MOON REAL three genuine contact damages ",damages)
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	bell(data);moon(data)
	print("NATIVE_RUNE_DRAFT_BELL_MOON PASS actual fixed delayed echo and Moon Lance third contact, no pre-impact damage")
	quit()
