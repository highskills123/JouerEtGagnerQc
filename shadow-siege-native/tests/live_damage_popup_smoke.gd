extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var d:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=DATA.new(d,0)
	b.spawn("shield")
	var e:Dictionary=b.enemies[0]
	e.shield=10;e.hp=100
	b.hit(e,15,1.0)
	assert(b.damage_popups.size()==1)
	var popup:Dictionary=b.damage_popups[0]
	assert(is_equal_approx(float(popup.shield),10.0) and is_equal_approx(float(popup.hp),5.0))
	b.hit(e,5,1.0)
	assert(b.damage_popups.size()==1 and is_equal_approx(float(popup.hp),10.0))
	b.hit(e,3,1.0,false,1.0,true)
	assert(is_equal_approx(float(popup.hp),10.0))
	b.tick_fx(0.2)
	e.hp=2;b.hit(e,100,1.0)
	assert(b.damage_popups.size()==2 and is_equal_approx(float(b.damage_popups[-1].hp),2.0))
	for i in range(60):
		b.spawn("scout");b.hit(b.enemies[-1],3,1.0)
	assert(b.damage_popups.size()==b.DAMAGE_POPUP_CAP)
	b.tick_fx(0.65)
	assert(b.damage_popups.is_empty())
	print("NATIVE_DAMAGE_POPUPS PASS actual shield and HP loss, overkill clamped, coalescing and bounded expiry")
	quit()
