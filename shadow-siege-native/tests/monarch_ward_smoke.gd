extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=DATA.new(catalog,15,"normal","yuki")
	b.wave=27
	assert(b.next_wave_intel().any(func(r):return r.type=="monarch" and "break crystal shield" in r.tip))
	assert(b.begin_wave() and "monarch" in b.queue)
	b.queue.clear();b.spawn("monarch");b.hero_attack_cd=100
	var e:Dictionary=b.enemies[0];e.progress=5.0;e.hp=e.max_hp*0.64
	b.step(0.02)
	assert(is_equal_approx(e.crystal_charge,3.4) and e.shield==roundf(e.max_hp*0.12) and "CRYSTAL WARD" in b.boss_status())
	# Actual guardian shot removes shield; bypassed hero skill cannot fake a break.
	b.tower_hit({"id":1,"type":"prism"},e,e.shield)
	b.step(0.02);assert(b.crystal_wards_broken==1 and e.crystal_charge==0 and b.enemies.size()==1)
	e.hp=e.max_hp*0.29
	for i in range(65):b.step(0.02)
	assert(e.boss_phase==2 and e.crystal_charge>0 and e.shield>0)
	for i in range(180):b.step(0.02)
	assert(e.crystal_charge==0 and e.shield==0 and b.crystal_wards_broken==1)
	assert(b.enemies.filter(func(a):return a.type=="lattice").size()==2)
	print("NATIVE_MONARCH_WARD PASS actual 65/30% shields, guardian interruption and failure escort spawn")
	quit()
