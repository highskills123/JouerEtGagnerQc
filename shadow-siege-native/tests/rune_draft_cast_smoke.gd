extends SceneTree
func _initialize()->void:call_deferred("run")
func play(data:Dictionary,kind:String)->void:
	var b:SiegeRuneDraftBattle
	for seed_id in range(1,100):
		var try_b:=SiegeRuneDraftBattle.new(data,seed_id)
		if kind in try_b.offers:b=try_b;break
	assert(b!=null and b.choose_guardian(kind))
	var cell:=Vector2i(2,3);assert(b.place(cell,kind))
	var tower:=b.tower_at(cell);var id:=int(tower.id)
	assert(b.begin_wave())
	# Natural live wave. Ignore any contact outside the test tower's
	# reach; the actual simulation creates the attack windup itself.
	for i in range(400):
		b.step(1.0/30.0)
		if b.draft_casts.has(id):break
	assert(b.draft_casts.has(id) and b.draft_cast_pose(tower)==1)
	var target:Dictionary={}
	for e in b.enemies:
		if int(e.id)==int(b.draft_casts[id].enemy):target=e;break
	assert(not target.is_empty())
	var before:float=target.hp;var progress:float=target.progress
	for i in range(4):b.step(1.0/30.0)
	assert(target.hp==before and b.draft_cast_pose(tower)==1 and not b.draft_casts[id].impact)
	for i in range(4):b.step(1.0/30.0)
	assert(b.draft_casts[id].contact and b.draft_cast_pose(tower)==2 and target.hp<before)
	var kind_fx:="draft_nova_impact" if kind=="nova" else "draft_gale_impact"
	assert(b.attack_fx.any(func(fx):return fx.kind==kind_fx))
	if kind=="gale":assert(target.progress<progress+.2)
	var projection:=SiegeLocalCombatProjection.snapshot(b)
	assert(projection.towers[0].pose==2 and projection.effects.any(func(fx):return fx.kind==kind_fx))
	for i in range(9):b.step(1.0/30.0)
	assert(b.draft_cast_pose(tower)==0 or b.draft_cast_pose(tower)==3)
	print("DRAFT ACTUAL CAST ",kind," real target HP ",before," -> ",target.hp," pose/time synchronized")
func run()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	play(data,"nova");play(data,"gale")
	print("NATIVE_RUNE_DRAFT_CAST PASS genuine delayed Nova impact and Gale push, no pre-contact damage, projected cast phases")
	quit()
