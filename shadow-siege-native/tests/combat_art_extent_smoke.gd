extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.start(0);await process_frame
	var f=scene.field
	var b=scene.battle
	var original_gold:int=b.gold
	var pos:=Vector2(4,4)
	var r:=64.0
	var extent:float=f.combat_art_extent(pos,r)
	var hero_extent:float=f.combat_art_extent(pos,r,true)
	assert(is_equal_approx(extent,r*1.28) and is_equal_approx(hero_extent,r*1.48))
	assert(is_equal_approx(f.combat_art_extent(Vector2(0,2),r),r*1.08))
	assert(is_equal_approx(f.combat_art_extent(Vector2(9,1),r,true),r*1.30))
	var anchor:=Vector2(280,220)
	var draw_at:Vector2=f.grounded_art_center(anchor,r*1.08,extent)
	assert(is_equal_approx(draw_at.y+extent*0.5,anchor.y+r*1.08*0.5))
	assert(b.place(Vector2i(4,4),"frost"))
	assert(b.gold==original_gold-int(b.data.towers.frost.cost))
	assert(b.tower_at(Vector2i(4,4)).cell==Vector2i(4,4))
	f.queue_redraw();await process_frame
	print("NATIVE_COMBAT_ART_EXTENT PASS enlarged interior sprites, original ground anchors, unchanged tile and cost")
	quit()
