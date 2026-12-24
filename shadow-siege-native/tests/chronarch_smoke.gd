extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0);b.gold=1500
	for cell in [Vector2i(1,1),Vector2i(2,1),Vector2i(1,3),Vector2i(8,7)]:assert(b.place(cell,"blade"))
	b.begin_wave();b.queue.clear();b.hero_attack_cd=200
	b.spawn("chronarch")
	var e:Dictionary=b.enemies[0];e.progress=1.0;e.hp=e.max_hp*0.64
	for t in b.towers:t.cooldown=100
	b.step(0.01)
	assert(e.chrono_charge==2.8 and "0/3" in b.boss_status())
	for i in range(3):b.tower_hit(b.towers[0],e,1.0)
	assert(e.chrono_sources.size()==1)
	b.hit(e,1.0)
	assert(e.chrono_sources.size()==1)
	b.tower_hit(b.towers[1],e,1.0);b.tower_hit(b.towers[2],e,1.0)
	assert(e.chrono_sources.size()==3)
	b.step(0.01)
	assert(e.chrono_charge==0 and b.chronolocks_broken==1)
	e.chrono_recover=0;e.hp=e.max_hp*0.29
	b.step(0.01);assert(e.chrono_charge==2.8)
	b.update_boss(e,2.8)
	assert(b.towers[0].time_lock==2.2 and b.towers[1].time_lock==2.2 and b.towers[2].time_lock==2.2 and b.towers[3].time_lock==0)
	b.towers[0].cooldown=0
	var health:float=e.hp
	b.step(0.1)
	assert(is_equal_approx(b.towers[0].time_lock,2.1) and b.towers[0].cooldown==0 and e.hp==health)
	b.step(2.1);assert(b.towers[0].time_lock<=0.00001)
	b.step(0.01);b.step(0.01)
	assert(e.boss_phase==2 and e.chrono_charge==0)
	assert(b.towers[0].cooldown>0 and e.hp<health)
	var support=load("res://scripts/battle.gd").new(catalog,0);support.gold=1500
	assert(support.place(Vector2i(2,1),"blade") and support.place(Vector2i(1,1),"sun") and support.place(Vector2i(2,3),"weaver") and support.place(Vector2i(1,3),"beacon"))
	assert(not support.sun_source(support.towers[0]).is_empty() and not support.hero_weaver_source().is_empty())
	support.spawn("stalker");var stalker:Dictionary=support.enemies[0];stalker.progress=1;stalker.phase_veil=1.4
	assert(not support.beacon_source(stalker).is_empty())
	for idx in [1,2,3]:support.towers[idx].time_lock=2.2
	assert(support.sun_source(support.towers[0]).is_empty() and support.hero_weaver_source().is_empty() and support.beacon_source(stalker).is_empty())
	assert(support.begin_wave())
	assert(support.towers[1].time_lock==0 and not support.sun_source(support.towers[0]).is_empty())
	print("NATIVE_CHRONARCH PASS three actual unique sources, lock range, cooldown pause, resume, no third threshold")
	quit()
