extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var scene=load("res://main.tscn").instantiate();root.add_child(scene);await process_frame
	scene.set_process(false);scene.start(0);await process_frame
	var b=scene.battle
	var f=scene.field
	var origin:Vector2=b.hero_cell
	assert(not b.move_hero(Vector2i(-1,-1)) and b.hero_relocation_fx.is_empty())
	var target:=Vector2i(b.path[0])
	assert(Vector2(target)!=origin)
	assert(b.move_hero(target))
	var fx:Dictionary=b.hero_relocation_fx
	assert(fx.origin==origin and fx.target==Vector2(target) and b.hero_cell==Vector2(target))
	assert(b.hero_cd==1.0 and b.attack_fx.is_empty())
	assert(not b.move_hero(Vector2i(b.path[1])) and b.hero_relocation_fx==fx)
	var before:Array=f.visual_state_key()
	b.tick_fx(.1);assert(f.visual_state_key()!=before)
	b.tick_fx(.5);assert(b.hero_relocation_fx.is_empty())
	b.hero_cd=0.0
	assert(b.move_hero(target) and b.hero_relocation_fx.is_empty())
	print("NATIVE_HERO_RELOCATION_FX PASS legal actual move, endpoint trace, no damage, cooldown and expiry")
	quit()
