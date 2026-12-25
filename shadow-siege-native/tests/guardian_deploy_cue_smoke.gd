extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame
	var b=scene.battle;var f=scene.field
	var gold:int=b.gold
	assert(not b.place(Vector2i(b.path[0]),"blade") and b.guardian_cues.is_empty() and b.gold==gold)
	var cell:=Vector2i(1,1)
	assert(b.place(cell,"blade"))
	var t:Dictionary=b.tower_at(cell)
	assert(b.guardian_cues[t.id].kind=="deploy" and b.gold==gold-int(b.data.towers.blade.cost))
	assert(not b.place(cell,"blade") and b.guardian_cues.size()==1)
	var before:Array=f.visual_state_key()
	b.tick_fx(.1);assert(f.visual_state_key()!=before)
	var cost:int=b.upgrade_price(cell);gold=b.gold
	assert(b.upgrade(cell))
	assert(t.level==2 and b.gold==gold-cost and b.guardian_cues[t.id].kind=="upgrade")
	b.gold=0;assert(not b.upgrade(cell) and t.level==2)
	assert(b.sell(cell) and b.guardian_cues.is_empty())
	b.gold=100000
	for y in range(8):
		for x in range(10):
			if b.guardian_cues.size()>=b.GUARDIAN_CUE_CAP:break
			b.place(Vector2i(x,y),"blade")
		if b.guardian_cues.size()>=b.GUARDIAN_CUE_CAP:break
	assert(b.guardian_cues.size()==b.GUARDIAN_CUE_CAP)
	b.tick_fx(.6);assert(b.guardian_cues.is_empty())
	print("NATIVE_GUARDIAN_DEPLOY_CUE PASS real deploy, upgrade, sale, gold, bounded cues and expiry")
	quit()
