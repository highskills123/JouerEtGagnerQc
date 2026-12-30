extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var catalog:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign.json"))
	var b:=SiegeRuneFusionBattle.new(catalog,20261230,false)
	var original:=SiegeRuneDraftBattle.new(catalog,20261230,false)
	assert(b.offers==original.offers and b.gold==650 and original.gold==520)
	assert(b.map.name=="Runeforge Fusion" and original.map.name=="Runeforge Draft")
	assert(b.path.size()==33 and b.path.size()>original.path.size() and b.path_cells.size()==33)
	for i in range(1,b.path.size()):
		assert(absi(int(b.path[i].x-b.path[i-1].x))+absi(int(b.path[i].y-b.path[i-1].y))==1)
	assert(b.hero_cell==b.path[-1] and original.map.path!=b.map.path)
	assert(not b.place(Vector2i(b.path[1]),"spirit"))
	assert(b.choose_guardian(b.offers[0]))
	var a:=Vector2i(1,3);var c:=Vector2i(2,3);var d:=Vector2i(3,3);var e:=Vector2i(4,3)
	for cell in [a,c,d,e]:assert(b.place(cell,"spirit"))
	var reserved:=Vector2i(1,2);assert(b.place(reserved,"blade"))
	var cost:=int(catalog.towers.spirit.cost);var starting_gold:=b.gold;var start_count:=b.towers.size();var first_id:=int(b.tower_at(a).id)
	assert(not b.fuse(a,d) and not b.fuse(a,reserved) and not b.fuse(a,a) and not b.upgrade(a))
	assert(b.gold==starting_gold and b.towers.size()==start_count and b.fused_count==0)
	assert(b.fusion_neighbors(a)==[c])
	assert(b.fuse(a,c) and b.gold==starting_gold and b.tower_at(c).is_empty() and b.towers.size()==start_count-1)
	assert(b.tower_at(a).id==first_id and b.tower_at(a).level==2 and b.tower_at(a).spent==cost*2)
	assert(not b.fuse(a,d) and b.fuse(d,e))
	# The released square permits a later real purchase. Two neighboring
	# level-2 guardians can be merged only after an actual valid adjacency.
	assert(b.place(c,"blade"))
	assert(not b.fuse(a,d) and not b.fuse(a,c))
	assert(b.sell_value(a)==floori(cost*2*.6))
	var before_sell:=b.gold;assert(b.sell(a) and b.gold==before_sell+floori(cost*2*.6))
	assert(not b.sell(a) and b.tower_at(a).is_empty())
	# True wave state forbids forging an army mid-combat.
	assert(b.begin_wave())
	assert(not b.fuse(c,reserved) and not b.upgrade(d))
	for i in range(2400):
		b.step(1.0/30.0)
		if b.phase!="wave":break
	assert(b.phase=="build" and b.wave==1 and b.fused_count==2 and b.kills>0)
	# A real chain of two paid pairs can create tier III, preserving
	# all four costs, but a different-tier donor cannot be consumed.
	var chain:=SiegeRuneFusionBattle.new(catalog,738,false)
	for p in [a,c,d,e]:assert(chain.place(p,"spirit"))
	assert(chain.fuse(c,a) and chain.fuse(d,e) and chain.fuse(c,d))
	assert(chain.towers.size()==1 and chain.tower_at(c).level==3 and chain.tower_at(c).spent==4*cost and chain.tower_at(c).id==2)
	assert(chain.gold==650-4*cost and chain.fused_count==3)
	# Normal seed, kit and direct upgrades remain unchanged.
	assert(original.place(a,"spirit") and original.upgrade(a) and original.tower_at(a).level==2)
	print("NATIVE_RUNE_FUSION PASS two actually purchased adjacent guardians consumed/leveled, invalid rules, exact spent/refund, freed pad, true clear and unchanged normal Draft")
	quit()
