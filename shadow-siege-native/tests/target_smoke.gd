extends SceneTree
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.start(0)
	await process_frame
	var b=scene.battle
	assert(scene.priority_button.disabled)
	scene._tile(Vector2i(2,1))
	var t:Dictionary=b.towers[0]
	assert(t.priority=="first" and not scene.priority_button.disabled)
	b.begin_wave()
	b.spawn("titan");b.spawn("scout");b.spawn("boss");b.spawn("healer")
	var titan:Dictionary=b.enemies[0]
	var scout:Dictionary=b.enemies[1]
	var boss:Dictionary=b.enemies[2]
	var healer:Dictionary=b.enemies[3]
	titan.progress=1.2;scout.progress=2.9;boss.progress=1.5;healer.progress=2.4
	assert(is_same(b.target_for(t),scout))
	assert(b.set_priority(t.cell,"boss") and is_same(b.target_for(t),boss))
	healer.heal_cd=2.3 # isolate targeting from the independently tested healing pulse
	var old_health:float=boss.hp
	b.hero_attack_cd=100
	b.step(0.01)
	assert(boss.hp==old_health and b.blade_frame(t.id)==0)
	b.step(0.14)
	assert(boss.hp<old_health)
	assert(b.set_priority(t.cell,"support") and is_same(b.target_for(t),healer))
	assert(b.set_priority(t.cell,"shielded") and is_same(b.target_for(t),titan))
	assert(not b.set_priority(t.cell,"invalid"))
	scene.priority_button.pressed.emit()
	assert(t.priority=="boss" and "BOSS" in scene.priority_button.text)
	print("NATIVE_TARGET PASS actual boss shot, support and shield preferences, selected control")
	quit()
