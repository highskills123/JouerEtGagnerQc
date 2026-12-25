extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var d:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=DATA.new(d,23,"normal","ren")
	assert(b.begin_wave());b.queue.clear();b.spawn("sphinx")
	var e:Dictionary=b.enemies[0];e.hp=e.max_hp*.67
	b.update_sphinx(e,.01);assert(e.sphinx_charge>0)
	var hp:float=e.hp;var shield:float=e.shield
	b.update_sphinx(e,2.7)
	var fx:Dictionary=b.attack_fx[-1]
	assert(fx.kind=="sphinx_ward_raise" and is_equal_approx(fx.shield_gain,e.shield-shield) and fx.shield_gain>0)
	assert(e.hp==hp and b.sphinx_wards_raised==1)
	e.hp=e.max_hp*.31;b.update_sphinx(e,1.21)
	assert(e.sphinx_charge>0)
	e.etcher_time=1.0;shield=e.shield
	b.update_sphinx(e,.02)
	assert(b.attack_fx[-1].kind=="sphinx_riddle_break" and e.shield==shield and b.sphinx_rituals_broken==1)
	# If the boss already has a larger shield, completion is real but
	# never displays a fabricated gain.
	b.spawn("sphinx");var other:Dictionary=b.enemies[-1]
	other.hp=other.max_hp*.67;other.shield=other.max_hp
	b.update_sphinx(other,.01);b.update_sphinx(other,2.7)
	assert(b.attack_fx[-1].kind=="sphinx_ward_raise" and b.attack_fx[-1].shield_gain==0)
	print("NATIVE_SPHINX_RESOLUTION_FX PASS actual shield gain, no HP heal, genuine mark break, zero-gain guard")
	quit()
