extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0)
	b.begin_wave();b.queue.clear();b.hero_attack_cd=200
	for kind in ["regent","scout","shield","scout","empress"]:b.spawn(kind)
	var e:Dictionary=b.enemies[0]
	var near:Dictionary=b.enemies[1]
	var shielded:Dictionary=b.enemies[2]
	var far:Dictionary=b.enemies[3]
	var boss:Dictionary=b.enemies[4]
	e.progress=2;near.progress=2.1;shielded.progress=2.2;far.progress=9;boss.progress=2.3
	var shield_before:float=shielded.shield
	e.hp=e.max_hp*0.64;b.step(0.01)
	assert(e.mist_charge==2.0 and "VEIL" in b.boss_status())
	# First veil interrupted by actual frost hit.
	assert(b.place(Vector2i(2,1),"frost"))
	var t:Dictionary=b.tower_at(Vector2i(2,1))
	b.tower_hit(t,e,1);t.cooldown=100;b.step(0.01)
	assert(e.mist_charge==0 and near.shield==0 and b.mist_veils_broken==1)
	b.towers.clear();e.slow=0;e.freeze=0;e.hp=e.max_hp*0.29;e.mist_recover=0
	b.update_boss(e,0.01);assert(e.mist_charge==2.0)
	b.update_boss(e,2.0)
	assert(near.shield==roundf(near.max_hp*0.2) and near.max_shield==near.shield)
	assert(shielded.shield==maxf(shield_before,roundf(shielded.max_hp*0.2)))
	assert(far.shield==0 and boss.shield==0)
	e.hp=e.max_hp*0.1;e.mist_recover=0;b.update_boss(e,0.01)
	assert(e.mist_charge==0 and e.boss_phase==2)
	print("NATIVE_MIST PASS two 65/30% veils; actual frost cancellation, escort shields only in radius, no stacking or boss shields")
	quit()
