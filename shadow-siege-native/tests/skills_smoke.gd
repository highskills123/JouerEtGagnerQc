extends SceneTree
func _initialize()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var script=load("res://scripts/battle.gd")
	var yuki=script.new(data,0,"normal","yuki")
	assert(yuki.begin_wave())
	assert(not yuki.cast(Vector2i(9,7)) and yuki.skill_cd==0)
	yuki.spawn("titan")
	var e:Dictionary=yuki.enemies[0]
	assert(yuki.cast(Vector2i(0,2)))
	assert(e.freeze==2.8 and e.frost_sigil)
	e.shield=0.0
	var before:float=e.hp
	yuki.guardian_hit(e,20.0,1.0)
	assert(is_equal_approx(before-e.hp,25.0) and not e.frost_sigil)
	before=e.hp
	yuki.guardian_hit(e,20.0,1.0)
	assert(is_equal_approx(before-e.hp,20.0))
	var ren=script.new(data,0,"normal","ren")
	ren.begin_wave()
	ren.spawn("titan")
	e=ren.enemies[0]
	var shield:float=e.shield
	before=e.hp
	assert(ren.cast(Vector2i(0,2)))
	assert(e.shield==shield and is_equal_approx(before-e.hp,155.0) and e.storm_mark==4.0)
	e.shield=0.0
	before=e.hp
	ren.guardian_hit(e,20.0,1.0)
	assert(is_equal_approx(before-e.hp,23.0))
	var akira=script.new(data,0,"normal","akira")
	akira.begin_wave()
	akira.spawn("titan")
	e=akira.enemies[0]
	assert(akira.cast(Vector2i(0,2)))
	assert(e.burn==4.0 and e.burn_dps==22.0)
	print("NATIVE_SKILLS PASS empty cast, Yuki freeze/shatter, Ren shield pierce/mark, Akira burn")
	quit()
