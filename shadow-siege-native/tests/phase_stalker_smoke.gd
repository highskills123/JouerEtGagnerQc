extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0)
	assert(b.place(Vector2i(2,1),"spirit"))
	b.begin_wave();b.queue.clear();b.hero_attack_cd=100
	b.spawn("stalker");b.spawn("scout")
	var e:Dictionary=b.enemies[0];var other:Dictionary=b.enemies[1]
	e.progress=2.1;other.progress=1.9;e.max_hp=1000;e.hp=e.max_hp*0.54
	b.update_phase_stalker(e,0.01)
	assert(b.phase_veiled(e) and e.phase_veil==1.4)
	var tower:Dictionary=b.tower_at(Vector2i(2,1))
	assert(b.target_for(tower).id==other.id)
	# A previously aimed area hit or hero skill can still damage the veiled foe.
	var before:float=e.hp
	b.guardian_hit(e,3.0);assert(e.hp<before)
	before=e.hp
	assert(b.cast(Vector2i(b.point(e).round())));assert(e.hp<before)
	assert(e.hp>0)
	b.update_phase_stalker(e,1.4)
	assert(not b.phase_veiled(e) and b.target_for(tower).id==e.id)
	b.update_phase_stalker(e,0.1);assert(not b.phase_veiled(e) and e.phase_used)
	print("NATIVE_PHASE_STALKER PASS one-time 55% veil, excludes direct targets, area/hero damage remains possible, expires")
	quit()
