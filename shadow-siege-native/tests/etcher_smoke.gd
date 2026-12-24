extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0,"normal","ren")
	assert(b.place(Vector2i(1,1),"etcher"))
	b.begin_wave();b.queue.clear()
	b.spawn("scout");var e:Dictionary=b.enemies[0];e.progress=1.0;e.hp=1000.0;e.max_hp=1000.0
	var t:Dictionary=b.towers[0]
	b.tower_hit(t,e,10)
	assert(e.etcher_time==3.5)
	b.tower_hit(t,e,10)
	assert(e.etcher_time==3.5)
	t.cooldown=100;b.step(0.1)
	assert(e.etcher_time>3.3 and e.etcher_time<3.5)
	# A real hero normal attack does not consume the mark.
	assert(b.hero_attack_cd>0)
	var before:float=e.hp
	assert(b.cast(Vector2i(1,2)))
	assert(e.etcher_time==0 and is_equal_approx(before-e.hp,float(b.hero.skillDamage)*1.25))
	b.tower_hit(t,e,1.0);assert(e.etcher_time==3.5)
	b.hero_attack_cd=100;b.step(3.5)
	assert(e.etcher_time==0)
	b.skill_cd=0;before=e.hp
	assert(b.cast(Vector2i(b.point(e).round())))
	assert(is_equal_approx(before-e.hp,float(b.hero.skillDamage)))
	print("NATIVE_ETCHER PASS real nonstacking mark refresh, normal hero attack preserves, skill consumes, expiry")
	quit()
