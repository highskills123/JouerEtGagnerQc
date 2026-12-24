extends SceneTree
const DATA=preload("res://scripts/battle.gd")
const CP=preload("res://scripts/battle_checkpoint.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	var d:Dictionary=scene.catalog
	var b=DATA.new(d,21,"siege")
	assert(b.guardian_capacity==18 and DATA.new(d,21,"normal").guardian_capacity==80 and DATA.new(d,21,"siege","akira",true).guardian_capacity==80)
	# Starting legitimate gold covers 18 cheap Blade guardians.
	var free:Array[Vector2i]=[]
	for y in range(8):
		for x in range(10):
			var c:=Vector2i(x,y)
			if not b.path_cells.has(c) and not b.blocked_cells.has(c):free.append(c)
	for i in range(18):assert(b.place(free[i],"blade"))
	var remaining:int=b.gold
	assert(not b.place(free[18],"blade") and b.gold==remaining and b.towers.size()==18)
	var cp=CP.new("user://abyssal-cap.json");assert(cp.save(b,21,"siege"))
	var restored=cp.restore_checkpoint(d,25);assert(restored.guardian_capacity==18 and restored.towers.size()==18)
	assert(cp.discard())
	var raw=cp.capture(b,21,"siege")
	var illicit:Dictionary=raw.towers[-1].duplicate(true);illicit.id=raw.next_tower_id;illicit.cell=[free[18].x,free[18].y]
	raw.next_tower_id+=1;raw.towers.append(illicit)
	assert(cp.decode(raw,d,25)==null)
	assert(b.sell(free[0]) and b.place(free[18],"blade") and b.towers.size()==18)
	print("NATIVE_ABYSSAL_CAP PASS real deployment limit, no spent gold, sale frees slot, restore rejects extra")
	quit()
