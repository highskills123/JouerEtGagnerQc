extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var d:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=DATA.new(d,0);b.begin_wave();b.queue.clear();b.hero_attack_cd=100
	b.spawn("scout");b.spawn("swift")
	var e:Dictionary=b.enemies[0];e.progress=1.7
	var actual:Vector2=b.point(e)
	var gold:int=b.gold
	b.hit(e,1000.0)
	var leak:Dictionary=b.enemies[1];leak.progress=float(b.path.size()-1)-0.01
	b.step(0.05)
	assert(b.enemies.is_empty() and b.kills==1 and b.defeat_fx.size()==1)
	assert(b.defeat_fx[0].position==actual and b.defeat_fx[0].type=="scout")
	assert(b.gold==gold+int(d.enemies.scout.bounty)+29 and b.lives==14)
	for i in range(55):
		b.spawn("scout");b.add_defeat_fx(b.enemies[-1])
	assert(b.defeat_fx.size()==b.DEFEAT_FX_CAP)
	b.tick_fx(0.53);assert(b.defeat_fx.is_empty())
	print("NATIVE_DEFEAT_DISSOLVE PASS real kill-only effect, actual last position, bounded expiry and rewards unchanged")
	quit()
