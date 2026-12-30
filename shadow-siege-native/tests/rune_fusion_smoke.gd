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
	var stable_towers:=b.towers.duplicate(true)
	var preview:=b.fusion_preview(a,c)
	assert(preview.tier==2 and is_equal_approx(preview.range_before,b.guardian_range(b.tower_at(a))) and is_equal_approx(preview.range_after,preview.range_before+.2))
	assert(preview.before_cells==preview.after_cells+preview.lost.size()-preview.gained.size())
	assert(preview.before_cells==5 and preview.after_cells==5 and preview.lost.is_empty() and preview.gained.is_empty() and b.fusion_preview(a,d).is_empty() and b.fusion_preview(a,reserved).is_empty())
	assert(b.gold==starting_gold and b.towers==stable_towers and b.last_fusion.is_empty())
	var reverse:=b.fusion_preview(c,a)
	assert(reverse.before_cells==preview.before_cells and reverse.tier==preview.tier)
	assert(b.fuse(a,c) and b.gold==starting_gold and b.tower_at(c).is_empty() and b.towers.size()==start_count-1)
	assert(b.tower_at(a).id==first_id and b.tower_at(a).level==2 and b.tower_at(a).spent==cost*2)
	assert(is_equal_approx(b.guardian_range(b.tower_at(a)),preview.range_after) and b.fusion_preview(a,c).is_empty())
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
	# This legal pair really loses coverage near the northern turn while
	# gaining a new route cell at the western entrance.
	var coverage:=SiegeRuneFusionBattle.new(catalog,739,false)
	var western:=Vector2i(4,2);var eastern:=Vector2i(5,2)
	assert(coverage.place(western,"spirit") and coverage.place(eastern,"spirit"))
	var tradeoff:=coverage.fusion_preview(western,eastern)
	assert(tradeoff.before_cells==4 and tradeoff.after_cells==2)
	assert(tradeoff.gained==[Vector2i(2,4)] and tradeoff.lost==[Vector2i(7,3),Vector2i(7,2),Vector2i(7,1)])
	assert(coverage.fuse(western,eastern) and is_equal_approx(coverage.guardian_range(coverage.tower_at(western)),tradeoff.range_after))

	# Normal seed, kit and direct upgrades remain unchanged.
	assert(original.place(a,"spirit") and original.upgrade(a) and original.tower_at(a).level==2)
	print("NATIVE_RUNE_FUSION PASS two actually purchased adjacent guardians consumed/leveled, invalid rules, exact spent/refund, freed pad, true clear and unchanged normal Draft")
	quit()
