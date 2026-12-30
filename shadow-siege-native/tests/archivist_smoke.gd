extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0,"normal","akira");b.gold=500
	assert(b.place(Vector2i(1,1),"blade"));b.begin_wave();b.queue.clear()
	b.spawn("archivist");var e:Dictionary=b.enemies[0];e.progress=1.8;e.hp=e.max_hp*0.64
	b.towers[0].cooldown=100;b.hero_attack_cd=100
	b.step(0.01)
	assert(e.study_charge==3.2 and "ARCHIVE SEAL" in b.boss_status())
	assert(SiegeArchivistFX.visual(e)=={"pose":1,"phase":"charge","remaining":1.0,"hits":0})
	b.tower_hit(b.towers[0],e,1);assert(e.study_hits==0)
	assert(b.cast(Vector2i(2,2)));assert(e.study_hits==0)
	b.hero_attack_cd=0;b.step(0.01);b.step(0.15)
	assert(e.study_hits==1 and SiegeArchivistFX.visual(e).hits==1)
	b.step(0.36)
	b.hero_attack_cd=0;b.step(0.01);b.step(0.15)
	assert(e.study_hits==2 and e.study_charge==0 and b.archive_seals_broken==1)
	assert(SiegeArchivistFX.visual(e).phase=="broken" and SiegeArchivistFX.visual(e).pose==3)
	e.hp=e.max_hp*0.29;e.study_recover=0;b.hero_attack_cd=100
	b.step(0.01);assert(e.study_charge==3.2)
	b.update_archivist(e,1.8)
	assert(SiegeArchivistFX.visual(e).pose==2 and SiegeArchivistFX.visual(e).phase=="charge")
	b.update_archivist(e,float(e.study_charge))
	assert(SiegeArchivistFX.visual(e).phase=="sealed" and SiegeArchivistFX.visual(e).pose==3)
	assert(b.hero_seal_time==4 and b.hero_skill_recovery()==0)
	b.skill_cd=12;b.step(1.0);assert(b.skill_cd==12 and b.hero_seal_time==3)
	assert(b.move_hero(Vector2i(b.path[1])))
	b.step(3.5)
	assert(b.hero_seal_time==0 and is_equal_approx(b.skill_cd,11.5))
	assert(e.boss_phase==2 and e.study_charge==0)
	assert(SiegeArchivistFX.visual(e).phase=="idle" and SiegeArchivistFX.visual(e).pose==0)
	print("NATIVE_ARCHIVIST PASS two real normal hero hits, skill/guardian not count, timed seal and partial expiry")
	quit()
