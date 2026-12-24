extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=DATA.new(catalog,13,"normal","ren")
	var surv=DATA.new(catalog,0);surv.configure_survival();assert("cog" in surv.wave_queue(32))
	b.wave=5
	assert(b.next_wave_intel().any(func(r):return r.type=="cog" and "alternate guardians" in r.tip))
	assert(b.place(Vector2i(1,0),"blade") and b.place(Vector2i(2,0),"blade"))
	assert(b.begin_wave());b.queue.clear();b.spawn("cog")
	var e:Dictionary=b.enemies[0];e.hp=10000.0;e.max_hp=e.hp
	var a:Dictionary=b.tower_at(Vector2i(1,0));var c:Dictionary=b.tower_at(Vector2i(2,0))
	var before:float=e.hp
	b.tower_hit(a,e,100.0);assert(is_equal_approx(before-e.hp,100.0) and not b.cog_guarded(e))
	before=e.hp;b.tower_hit(a,e,100.0);assert(is_equal_approx(before-e.hp,65.0) and b.cog_guarded(e))
	before=e.hp;b.tower_hit(c,e,100.0);assert(is_equal_approx(before-e.hp,100.0) and not b.cog_guarded(e))
	before=e.hp;b.tower_hit(c,e,100.0);assert(is_equal_approx(before-e.hp,65.0) and b.cog_guarded(e))
	before=e.hp;b.tower_hit(a,e,100.0);assert(is_equal_approx(before-e.hp,100.0))
	print("NATIVE_COG_ADAPTATION PASS real tower IDs, repeat damage reduction and alternating restoration")
	quit()
