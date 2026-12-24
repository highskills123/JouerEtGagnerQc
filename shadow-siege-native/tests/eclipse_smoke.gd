extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var script=load("res://scripts/battle.gd")
	var b=script.new(catalog,0,"normal","yuki")
	b.begin_wave();b.spawn("boss")
	var e:Dictionary=b.enemies[0]
	e.hp=e.max_hp*0.49
	b.update_boss(e,0.01)
	assert(e.boss_phase==1 and e.shield==roundf(e.max_hp*0.12))
	e.hp=e.max_hp*0.21
	b.update_boss(e,0.01)
	assert(e.boss_phase==2 and e.eclipse_charge==3.0 and "WARD" in b.boss_status())
	var shield:float=e.shield
	assert(b.cast(Vector2i(0,2)))
	assert(e.eclipse_charge==0 and b.wards_interrupted==1)
	var after:float=e.shield
	b.update_boss(e,3.5)
	assert(e.shield==after and after<shield)
	var failed=script.new(catalog,0)
	failed.begin_wave();failed.spawn("boss")
	var boss:Dictionary=failed.enemies[0]
	boss.hp=boss.max_hp*0.2
	failed.update_boss(boss,0.01)
	var initial:float=boss.shield
	failed.update_boss(boss,3.1)
	assert(boss.eclipse_charge==0 and boss.shield==initial+roundf(boss.max_hp*0.10))
	assert("Ward restored" in failed.boss_status())
	print("NATIVE_ECLIPSE PASS two phases, shield, timer, real skill interruption and failure branch")
	quit()
