extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var d:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=DATA.new(d,24,"nightmare","akira")
	assert(b.place(Vector2i(0,5),"spirit") and b.place(Vector2i(2,5),"frost") and b.place(Vector2i(4,5),"prism") and b.begin_wave())
	b.queue.clear();b.spawn("prismoracle")
	var e:Dictionary=b.enemies[0]
	b.hit(e,e.max_hp*.26,1.0,true);b.update_boss(e,.01)
	assert(e.boss_phase==1 and e.oracle_charge==2.8 and "PRISM WARD" in b.boss_status())
	var field:Control=load("res://scripts/field.gd").new()
	var art:Texture2D=field.oracle_seal_texture(e)
	var pixels:=art.get_image()
	if pixels.is_compressed():pixels.decompress()
	assert(art.get_width()==768 and pixels.detect_alpha()!=Image.ALPHA_NONE)
	b.tower_hit(b.towers[0],e,5.0);b.tower_hit(b.towers[0],e,5.0)
	assert(e.oracle_sources.size()==1)
	b.tower_hit(b.towers[1],e,5.0);b.update_boss(e,.05)
	assert(e.oracle_charge==0 and b.oracle_seals_broken==1 and e.shield==0)
	assert(field.oracle_seal_texture(e)==null);field.free()
	# The second actual seal locks at most two nearby guardians.
	b.hit(e,e.max_hp*.25,1.0,true);b.update_boss(e,1.21)
	assert(e.boss_phase==2 and e.oracle_charge>0 and e.oracle_sources.is_empty())
	b.update_boss(e,2.9)
	assert(e.oracle_charge==0 and b.oracle_seals_released==1)
	assert(b.towers[0].time_lock==2.8 and b.towers[1].time_lock==2.8 and b.towers[2].time_lock==0)
	# The third actual seal raises movement pressure for living escorts.
	b.hit(e,e.max_hp*.25,1.0,true);b.update_boss(e,1.21)
	assert(e.boss_phase==3 and e.oracle_charge>0)
	b.spawn("scout");var escort:Dictionary=b.enemies.back()
	b.update_boss(e,2.9)
	assert(e.oracle_surge==2.7 and escort.courier_haste==3.0 and b.oracle_seals_released==2)
	b.update_boss(e,3.0);assert(e.oracle_surge==0)
	# Untouched first ward and real cast interrupt on another boss.
	b.enemies.clear();b.spawn("prismoracle");var ward:Dictionary=b.enemies[0]
	b.hit(ward,ward.max_hp*.26,1.0,true);b.update_boss(ward,.01);b.update_boss(ward,2.9)
	assert(ward.shield==roundf(ward.max_hp*.1) and b.oracle_seals_released==3)
	b.enemies.clear();b.spawn("prismoracle");var cast_target:Dictionary=b.enemies[0]
	b.hit(cast_target,cast_target.max_hp*.26,1.0,true);b.update_boss(cast_target,.01)
	assert(b.cast(Vector2i(b.point(cast_target).round())) and cast_target.oracle_charge==0 and b.oracle_seals_broken==2)
	print("NATIVE_ORACLE_SEALS PASS three distinct real effects, distinct guardian sources, genuine skill interruption and bounded aftermath")
	quit()
