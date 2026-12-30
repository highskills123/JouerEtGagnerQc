extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=DATA.new(catalog,14,"normal","ren")
	var surv=DATA.new(catalog,0);surv.configure_survival();assert("ink" in surv.wave_queue(36))
	b.wave=5
	assert(b.next_wave_intel().any(func(r):return r.type=="ink" and "two normal hero hits" in r.tip))
	assert(b.begin_wave());b.queue.clear();b.spawn("ink")
	var e:Dictionary=b.enemies[0];e.freeze=100.0;e.hp=10000.0;e.max_hp=e.hp
	var before:float=e.hp
	b.guardian_hit(e,100.0);assert(is_equal_approx(before-e.hp,60.0) and b.ink_veiled(e) and SiegeInkFX.visual(e).pose==0)
	b.hero_cell=b.point(e);b.hero_attack_cd=100
	assert(b.cast(Vector2i(b.point(e))) and e.ink_hits==0)
	b.hero_attack_cd=0;b.step(0.01)
	assert(e.ink_hits==1 and b.ink_veiled(e) and SiegeInkFX.visual(e).pose==1 and SiegeInkFX.visual(e).remaining_hits==1)
	b.hero_attack_cd=0;b.step(0.01)
	assert(e.ink_hits==2 and not b.ink_veiled(e) and SiegeInkFX.visual(e).pose==2 and SiegeInkFX.visual(e).remaining_hits==0)
	e.storm_mark=0.0;before=e.hp;b.guardian_hit(e,100.0)
	assert(is_equal_approx(before-e.hp,100.0))
	assert(b.attack_fx.any(func(f):return f.color==Color("#e5d8ff")))
	b.hero_attack_cd=100;b.step(1.0)
	assert(SiegeInkFX.visual(e).pose==3 and SiegeInkFX.visual(e).rupture==0 and b.ink_veils_broken==1)
	b.hit(e,20000.0);b.step(.01)
	assert(b.defeat_fx.any(func(ghost):return ghost.type=="ink" and ghost.ink_hits==2))
	print("NATIVE_INK_VEIL PASS real 40% resistance, normal hero hit counters, skill does not consume, Survival wave")
	quit()
