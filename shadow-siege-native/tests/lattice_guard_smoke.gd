extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=DATA.new(catalog,15)
	var surv=DATA.new(catalog,0);surv.configure_survival();assert("lattice" in surv.wave_queue(45))
	b.wave=6
	assert(b.next_wave_intel().any(func(r):return r.type=="lattice" and "freeze" in r.tip))
	assert(b.begin_wave());b.queue.clear()
	for kind in ["lattice","scout","lattice","monarch"]:b.spawn(kind)
	var e:Dictionary=b.enemies[0];var a:Dictionary=b.enemies[1]
	e.hp=10000;e.max_hp=e.hp
	assert(b.lattice_source(e)==a)
	var hp:float=e.hp;b.hit(e,100.0);assert(is_equal_approx(hp-e.hp,75.0))
	hp=e.hp;var ally_hp:float=a.hp;b.hit(a,100.0);assert(e.hp==hp and is_equal_approx(ally_hp-a.hp,100.0)) # guard protects only its owner
	a.progress=3.0;assert(b.lattice_source(e).is_empty())
	hp=e.hp;b.hit(e,100.0);assert(is_equal_approx(hp-e.hp,100.0))
	a.hp=1000;a.progress=0.0;e.freeze=1.0
	assert(b.lattice_source(e).is_empty())
	hp=e.hp;b.tower_hit({"type":"glacier","id":1},e,100.0)
	assert(is_equal_approx(hp-e.hp,150.0))
	print("NATIVE_LATTICE_GUARD PASS actual protection solely self, isolated/frozen counter, Glacier damage")
	quit()
