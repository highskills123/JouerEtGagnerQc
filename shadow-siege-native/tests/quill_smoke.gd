extends SceneTree
func _initialize()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=load("res://scripts/battle.gd").new(catalog,0,"normal","ren")
	b.begin_wave();b.queue.clear();b.spawn("scout")
	var e:Dictionary=b.enemies[0];e.hp=1000;e.progress=2
	b.tower_hit({"type":"quill"},e,10);assert(e.quill_time==2.8)
	b.tower_hit({"type":"blade"},e,10);assert(e.quill_time==2.8)
	assert(b.cast(Vector2i(b.point(e).round())) and e.quill_time==2.8)
	var before:float=e.hp
	b.hero_attack_cd=0;b.step(0.01)
	assert(is_equal_approx(e.hp,before-float(b.hero.damage)*1.4) and e.quill_time==0)
	before=e.hp;b.hero_attack_cd=0;b.step(0.01)
	assert(is_equal_approx(e.hp,before-float(b.hero.damage)))
	b.tower_hit({"type":"quill"},e,10);b.hero_attack_cd=100
	b.step(2.9);assert(e.quill_time==0)
	print("NATIVE_QUILL PASS mark, normal hero attack +40%, skill/guardian exclusion and expiry")
	quit()
