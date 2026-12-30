extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=DATA.new(catalog,14,"normal","ren")
	assert(b.begin_wave());b.queue.clear();b.spawn("scout");b.spawn("nullscribe")
	var e:Dictionary=b.enemies[0];var null_scribe:Dictionary=b.enemies[1]
	e.hp=10000;e.max_hp=10000;e.progress=2.0;null_scribe.progress=2.1
	assert(SiegeMarkFX.active_marks(e).is_empty())
	b.tower_hit({"type":"quill","id":1},e,1.0)
	b.tower_hit({"type":"etcher","id":2},e,1.0)
	b.tower_hit({"type":"harp","id":3},e,1.0)
	var marks:=SiegeMarkFX.active_marks(e)
	assert(marks.map(func(row):return row.kind)==["quill","etcher","harp"])
	for mark in marks:assert(is_equal_approx(mark.fraction,1.0))
	# The real alternate guardian hit consumes only Harp; the real
	# normal hero hit consumes only Quill; the real skill consumes Etcher.
	b.tower_hit({"type":"blade","id":4},e,1.0)
	assert(SiegeMarkFX.active_marks(e).map(func(row):return row.kind)==["quill","etcher"])
	b.hero_normal_hit(e)
	assert(SiegeMarkFX.active_marks(e).map(func(row):return row.kind)==["etcher"])
	assert(b.cast(Vector2i(b.point(e).round())))
	assert(SiegeMarkFX.active_marks(e).is_empty())
	b.tower_hit({"type":"quill","id":1},e,1.0)
	b.tower_hit({"type":"etcher","id":2},e,1.0)
	b.tower_hit({"type":"harp","id":3},e,1.0)
	assert(SiegeMarkFX.active_marks(e).size()==3)
	b.update_null_scribe(null_scribe,2.2)
	assert(null_scribe.null_pulse==.5 and SiegeMarkFX.active_marks(e).is_empty())
	b.tower_hit({"type":"quill","id":1},e,1.0)
	b.hero_attack_cd=100;null_scribe.freeze=10
	b.step(.4)
	marks=SiegeMarkFX.active_marks(e)
	assert(marks.size()==1 and marks[0].kind=="quill" and is_equal_approx(marks[0].fraction,2.4/2.8))
	b.hit(e,20000.0)
	assert(SiegeMarkFX.active_marks(e).is_empty())
	print("NATIVE_MARK_BADGES PASS real separate mark timers, actual consume/cleanse/expiry and no false dead badge")
	quit()
