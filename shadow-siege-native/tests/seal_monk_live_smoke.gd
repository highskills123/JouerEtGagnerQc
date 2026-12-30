extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=DATA.new(catalog,14,"normal","yuki");b.configure_rune_trial()
	var cell:=Vector2i(1,0);assert(b.place(cell,"exorcist"))
	var tower:Dictionary=b.tower_at(cell)
	assert(b.seal_pose(tower)==0 and b.begin_wave())
	var poses:Dictionary={};var real_seal:=false;var actual_silence:=false
	for i in range(5000):
		b.step(1.0/30.0)
		poses[b.seal_pose(tower)]=true
		var pulse:=b.seal_pulse(tower)
		if not pulse.is_empty():
			assert(int(pulse.guardian_id)==int(tower.id) and pulse.origin==Vector2(cell))
			if pulse.radius>0:real_seal=true
		for e in b.enemies:
			if SiegeSealFX.is_silenced(e):
				assert(e.type in DATA.SILENCE_SUPPORT_TYPES and e.silence>0.0 and e.silence<=2.5)
				actual_silence=true
		if poses.size()==4 and real_seal and actual_silence and not pulse.is_empty():break
	assert(poses.size()==4 and real_seal and actual_silence and not b.seal_pulse(tower).is_empty())
	var old_id:int=tower.id;assert(b.sell(cell) and b.place(cell,"exorcist"))
	assert(b.tower_at(cell).id!=old_id and b.seal_pulse(b.tower_at(cell)).is_empty())
	# Existing native rule suppresses exactly the four actual supports,
	# not a normal foe/boss, and does not pretend the others have silence.
	var isolated=DATA.new(catalog,0)
	for kind in ["binder","glassmender","leech","nullscribe","scout","boss","purifier"]:
		isolated.spawn(kind)
		var e:Dictionary=isolated.enemies.back()
		isolated.tower_hit({"type":"exorcist"},e,1.0)
		if kind in DATA.SILENCE_SUPPORT_TYPES:assert(SiegeSealFX.is_silenced(e) and e.silence==2.5)
		else:assert(not SiegeSealFX.is_silenced(e) and e.silence==0.0)
	assert("Also silences" not in str(catalog.towers.exorcist.desc))
	print("NATIVE_SEAL_MONK_LIVE PASS ordinary Rune Watch actual support silence and four cast phases, exact counter types and no stale visual")
	quit()
