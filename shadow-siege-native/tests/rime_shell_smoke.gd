extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var battle=DATA.new(catalog,16)
	var surv=DATA.new(catalog,0);surv.configure_survival();assert("rime" in surv.wave_queue(50))
	var wave:int=-1
	for i in range(battle.map.waveQueues.size()):
		if "rime" in battle.map.waveQueues[i]:wave=i;break
	assert(wave>=0)
	battle.wave=wave
	assert(battle.next_wave_intel().any(func(r):return r.type=="rime" and "35%" in r.tip))
	assert(battle.begin_wave());battle.queue.clear();battle.spawn("rime")
	var e:Dictionary=battle.enemies[0];e.hp=10000;e.max_hp=e.hp
	var hp:float=e.hp
	battle.tower_hit({"type":"blade","id":1},e,100.0);assert(is_equal_approx(hp-e.hp,100.0))
	battle.tower_hit({"type":"frost","id":2},e,16.0);assert(battle.rime_guarded(e))
	hp=e.hp;battle.tower_hit({"type":"blade","id":1},e,100.0);assert(is_equal_approx(hp-e.hp,65.0))
	e.slow=0.0;e.freeze=2.0;assert(battle.rime_guarded(e))
	battle.tower_hit({"type":"flame","id":3},e,26.0);assert(e.burn>0 and not battle.rime_guarded(e))
	hp=e.hp;battle.tower_hit({"type":"blade","id":1},e,100.0);assert(is_equal_approx(hp-e.hp,100.0))
	e.burn=0.0;assert(battle.rime_guarded(e))
	hp=e.hp;battle.hit(e,100.0,1.0,true);assert(is_equal_approx(hp-e.hp,100.0))
	print("NATIVE_RIME_SHELL PASS actual frost and burn attacks, full resistance restoration, piercing bypass, campaign and Survival scout")
	quit()
