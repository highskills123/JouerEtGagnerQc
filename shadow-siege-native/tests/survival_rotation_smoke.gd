extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0);b.configure_survival()
	var rotation=["empress","sovereign","regent","boss","tempest","matriarch"]
	for wave in range(1,201):
		var q:Array=b.wave_queue(wave)
		var count:=0
		for id in q:
			assert(catalog.enemies.has(id))
			if id in b.BOSS_TYPES:count+=1
		assert(count<=1 and q.size()<=71)
		if wave>=20 and wave%5==0:
			assert(q[-1]==rotation[int((wave-20)/5)%rotation.size()])
	assert("courier" in b.wave_queue(22) and "glassmender" in b.wave_queue(58))
	assert("moth" in b.wave_queue(31) and "stalker" in b.wave_queue(37))
	assert(b.wave_queue(45)[-1]=="matriarch")
	b.wave=19
	var intel:Array=b.next_wave_intel()
	assert(intel.any(func(r):return r.type=="empress" and "reflect" in r.tip))
	assert(b.begin_wave() and b.queue[-1]=="empress")
	# Real wave spawn, not just checking a definition table.
	b.hero_attack_cd=1000
	for i in range(4000):
		b.step(0.05)
		if b.enemies.any(func(e):return e.type=="empress"):break
		# Keep the long-wave test focused on spawning, without fake kills or gold.
		b.lives=b.max_lives
	assert(b.enemies.any(func(e):return e.type=="empress"))
	var late=load("res://scripts/battle.gd").new(catalog,0);late.configure_survival()
	late.wave=44
	assert(late.next_wave_intel().any(func(r):return r.type=="matriarch" and "2.4" in r.tip))
	assert(late.begin_wave())
	late.hero_attack_cd=1000
	var matriarch:Dictionary={}
	for i in range(4000):
		late.step(0.05)
		late.lives=late.max_lives
		for e in late.enemies:
			if e.type=="matriarch":matriarch=e;break
		if not matriarch.is_empty():break
	assert(not matriarch.is_empty())
	late.hero_cell=late.path[0];matriarch.hp=matriarch.max_hp*0.64
	late.step(0.01);assert(matriarch.astral_charge>0)
	late.step(0.01);assert(late.constellations_broken==1)
	print("NATIVE_SURVIVAL_ROTATION PASS all 200 queues, six tactical bosses and actual wave 20 and 45 boss spawns")
	quit()
