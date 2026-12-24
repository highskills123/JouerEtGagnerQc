extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0);b.configure_survival()
	var rotation=["empress","sovereign","regent","boss","tempest"]
	for wave in range(1,201):
		var q:Array=b.wave_queue(wave)
		var count:=0
		for id in q:
			assert(catalog.enemies.has(id))
			if id in b.BOSS_TYPES:count+=1
		assert(count<=1 and q.size()<=71)
		if wave>=20 and wave%5==0:
			assert(q[-1]==rotation[int((wave-20)/5)%5])
	assert("courier" in b.wave_queue(22) and "glassmender" in b.wave_queue(58))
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
	print("NATIVE_SURVIVAL_ROTATION PASS all 200 queues, five tactical bosses, courier scouts, and actual wave 20 Empress spawn")
	quit()
