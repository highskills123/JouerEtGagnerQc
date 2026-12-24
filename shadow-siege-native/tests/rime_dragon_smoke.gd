extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=DATA.new(catalog,16,"normal","akira")
	var wave:int=-1
	for i in range(b.map.waveQueues.size()):
		if "rimedragon" in b.map.waveQueues[i]:wave=i;break
	assert(wave>=0);b.wave=wave
	assert(b.next_wave_intel().any(func(r):return r.type=="rimedragon" and "ignite" in r.tip))
	assert(b.begin_wave());b.queue.clear();b.hero_attack_cd=100
	b.spawn("rimedragon");b.spawn("scout");b.spawn("scout");b.spawn("scout")
	var e:Dictionary=b.enemies[0];var near:Dictionary=b.enemies[1];var far:Dictionary=b.enemies[2];var burning:Dictionary=b.enemies[3]
	e.progress=4.0;near.progress=4.0;far.progress=15.0;burning.progress=4.0
	e.hp=e.max_hp*0.64
	b.step(0.02);assert(is_equal_approx(e.dragon_charge,3.0) and "RIME BREATH" in b.boss_status())
	b.tower_hit({"id":1,"type":"flame"},e,1.0)
	b.step(0.02);assert(b.rime_breaths_broken==1 and e.dragon_charge==0 and near.dragon_frost==0)
	e.hp=e.max_hp*0.29;e.burn=0.0
	for i in range(65):b.step(0.02)
	assert(e.boss_phase==2 and e.dragon_charge>0)
	# Keep test units next to/away from boss for the entire real countdown.
	for i in range(160):
		near.progress=e.progress;burning.progress=e.progress;far.progress=15.0
		burning.burn=5.0;burning.burn_dps=0.0
		b.step(0.02)
	assert(e.dragon_charge==0 and b.rime_breaths_broken==1)
	assert(b.dragon_frosted(near) and not b.dragon_frosted(far) and burning.dragon_frost==0)
	near.hp=1000;var hp:float=near.hp
	b.hit(near,100.0);assert(is_equal_approx(hp-near.hp,75.0))
	b.tower_hit({"id":1,"type":"flame"},near,1.0);assert(not b.dragon_frosted(near))
	hp=near.hp;b.hit(near,100.0);assert(is_equal_approx(hp-near.hp,100.0))
	print("NATIVE_RIME_DRAGON PASS real 65/30% charge, fire interruption, timed local frost armor and burn counter")
	quit()
