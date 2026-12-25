extends SceneTree
const DATA=preload("res://scripts/battle.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b=DATA.new(catalog,3,"siege")
	assert(b.gate_spawn_pulses.is_empty())
	b.spawn("scout",1)
	assert(b.gate_spawn_pulses.is_empty()) # generic spawn/summon is not a wave gate event
	b.enemies.clear()
	assert(b.begin_wave())
	b.step(.11)
	assert(b.enemies.size()==1 and b.enemies[0].lane==0 and b.gate_spawn_pulses.has(0))
	assert(not b.gate_spawn_pulses.has(1))
	b.tick_fx(.5)
	assert(b.gate_spawn_pulses.is_empty())
	b.spawn_timer=.01
	b.step(.02)
	assert(b.enemies[-1].lane==1 and b.gate_spawn_pulses.has(1))
	assert(not b.gate_spawn_pulses.has(0))
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.campaign.unlocked=25
	for realm in [0,1,3,16]:
		scene.start(realm);await process_frame
		var f=scene.field
		assert(f.gate_pulse_color()==(Color("#b6efff") if realm==3 else (Color("#ffbf6b") if realm==16 else (Color("#ffd0ef") if realm==0 else Color("#d5afff")))))
		assert(scene.battle.begin_wave())
		scene.battle.step(.11)
		var before:Array=f.visual_state_key()
		scene.battle.tick_fx(.1)
		assert(f.visual_state_key()!=before)
	print("NATIVE_REAL_GATE_SPAWN_PULSE PASS only actual queued wave spawns, both lanes, palette and expiry")
	quit()
