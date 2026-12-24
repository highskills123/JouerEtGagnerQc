extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=DATA.new(catalog,0);b.configure_survival()
	var seen:Dictionary={}
	for wave in range(1,201):
		var queue:Array=b.wave_queue(wave)
		if wave>=64 and wave%10==4:assert(queue[-1]=="rimedragon")
		if wave>=59 and wave%10==9:assert(queue[-1]=="monarch")
		for id in queue:
			if id in b.BOSS_TYPES:seen[id]=true
	assert(seen.size()==10 and seen.has("rimedragon"))
	b.wave=63
	assert(b.next_wave_intel().any(func(r):return r.type=="rimedragon" and "ignite" in r.tip))
	assert(b.begin_wave());b.hero_attack_cd=1000
	var e:Dictionary={}
	for i in range(5000):
		b.step(0.05);b.lives=b.max_lives
		for foe in b.enemies:
			if foe.type=="rimedragon":e=foe;break
		if not e.is_empty():break
	assert(not e.is_empty())
	e.hp=e.max_hp*0.64;b.step(0.02);assert(e.dragon_charge>0)
	b.tower_hit({"id":1,"type":"flame"},e,1.0);b.step(0.02)
	assert(b.rime_breaths_broken==1 and e.dragon_charge==0)
	print("NATIVE_SURVIVAL_RIME_DRAGON PASS ten tactical bosses, preserved rotation, actual wave 64 spawn and interrupted breath")
	quit()
